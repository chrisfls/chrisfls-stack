// OpenCode 2 plugin of chrisfls-stack, which the user's config names under "plugins". When a session is about
// to go idle, it runs scripts/keep-going.sh, as Claude Code's Stop hook does, with the server's text generation
// in place of a CLI, and prompts the session with the note the script prints. It does nothing unless the
// user set CHRISFLS_STACK_KEEP_GOING. The model is the one CHRISFLS_STACK_KEEP_GOING_MODEL_OPENCODE names,
// as <provider>/<model>, or else the cheapest priced model of the default model's provider.
//
// The types below hold only what this file uses, because package.json takes no runtime dependency.
import { execFile } from 'node:child_process'
import { fileURLToPath } from 'node:url'

type Part = { type: string; text?: string; name?: string; state?: { input?: Record<string, unknown> } }
type Message = { type: string; text?: string; agent?: string; content?: Part[]; snapshot?: { files?: string[] } }
type Idle = { sessionID: string; background: unknown[] }
type Model = {
	id: string
	providerID: string
	status: string
	enabled: boolean
	capabilities: { output: string[] }
	cost: { tier?: unknown; input: number; output: number }[]
}
type Context = {
	session: {
		// OpenCode waits for the hook, and runs its prompt in the same execution, so "opencode run" waits too.
		hook(name: 'experimental.idle', callback: (event: Idle) => Promise<void>): Promise<unknown>
		get(input: { sessionID: string }): Promise<{ parentID?: string }>
		context(input: { sessionID: string }): Promise<Message[]>
		prompt(input: { sessionID: string; text: string }): Promise<unknown>
	}
	model: {
		list(): Promise<{ data: Model[] }>
		default(): Promise<{ data: Model | null }>
	}
	experimental: {
		generate: { text(input: { prompt: string; model?: { providerID: string; id: string } }): Promise<{ text: string }> }
	}
}

const script = fileURLToPath(new URL('../../scripts/keep-going.sh', import.meta.url))

// The script always exits 0 and prints nothing on failure, so a failure to run it ends the turn too.
const run = (...args: string[]) =>
	new Promise<string>((done) => {
		execFile(script, args, { timeout: 30000 }, (error, stdout) => done(error ? '' : stdout.trim()))
	})

// The cheapest model, by its price per token before any long-context tier, that the default model's provider
// offers, or none when that provider lists no price, which leaves OpenCode's default.
const cheapest = async (ctx: Context) => {
	const chosen = (await ctx.model.default()).data
	if (!chosen) return
	const price = (model: Model) => {
		const base = model.cost.find((cost) => !cost.tier)
		return base ? base.input + base.output : Number.POSITIVE_INFINITY
	}
	const [model] = (await ctx.model.list()).data
		.filter((model) => model.providerID === chosen.providerID && model.enabled && model.status === 'active')
		.filter((model) => model.capabilities.output.some((kind) => kind.startsWith('text')) && Number.isFinite(price(model)))
		.sort((a, b) => price(a) - price(b))
	return model && { providerID: model.providerID, id: model.id }
}

export default {
	id: 'chrisfls-stack.keep-going',
	async setup(ctx: Context) {
		if (!process.env.CHRISFLS_STACK_KEEP_GOING) return
		// The notes this plugin sent, so that a turn that one started is not checked again.
		const sent = new Set<string>()

		const check = async (sessionID: string) => {
			// A subagent's session ends its turn into its parent, which checks its own.
			if ((await ctx.session.get({ sessionID })).parentID) return
			const messages = await ctx.session.context({ sessionID })
			const asked = messages.findLastIndex((message) => message.type === 'user')
			if (asked < 0 || sent.has(messages[asked]!.text ?? '')) return
			const replies = messages.slice(asked + 1).filter((message) => message.type === 'assistant')
			const last = replies.at(-1)
			if (!last) return
			const tools = replies.flatMap((reply) => [
				...(reply.content ?? []).flatMap((part) => {
					if (part.type !== 'tool') return []
					const { command, filePath, path } = part.state?.input ?? {}
					return [{ name: part.name, command, path: filePath ?? path }]
				}),
				...(reply.snapshot?.files ?? []).map((path) => ({ name: 'FileChange', path })),
			])
			const input = JSON.stringify({
				harness: 'opencode',
				permission_mode: last.agent === 'plan' ? 'plan' : 'default',
				last_assistant_message: (last.content ?? []).flatMap((part) => (part.type === 'text' ? [part.text] : [])).join('\n'),
				user_messages: messages.flatMap((message) =>
					message.type === 'user' && message.text && !sent.has(message.text) ? [message.text] : [],
				),
				tool_calls: tools,
			})
			const question = await run('ask', input)
			if (!question) return
			const { system, prompt, model } = JSON.parse(question) as { system: string; prompt: string; model: string }
			const [providerID, ...id] = model.split('/')
			const named = id.length ? { providerID: providerID!, id: id.join('/') } : undefined
			const small = named ?? (await cheapest(ctx))
			const answer = await ctx.experimental.generate.text({
				prompt: `${system}\n\n${prompt}`,
				...(small ? { model: small } : {}),
			})
			const decided = await run('decide', answer.text)
			if (!decided) return
			const note = (JSON.parse(decided) as { reason: string }).reason
			sent.add(note)
			await ctx.session.prompt({ sessionID, text: note })
		}

		await ctx.session.hook('experimental.idle', async ({ sessionID, background }) => {
			// Work that still runs wakes the session again, so the turn has not ended yet.
			if (background.length) return
			await check(sessionID).catch((error) => console.error(`keep-going: ${error}`))
		})
	},
}
