// OpenCode 2 plugin of chrisfls-stack, which the user's config names under "plugins". When a session is about
// to go idle, it runs scripts/keep-going.sh, as Claude Code's Stop hook does, with the server's text generation
// in place of a CLI, and scripts/question-in-chat.sh, as its other Stop hook does. It prompts the session with the
// notes they print. It asks no model until the user turns Keep going on. The model is the one CHRISFLS_STACK_KEEP_GOING_MODEL_OPENCODE names,
// as <provider>/<model>, or else the cheapest priced model of the default model's provider.
//
// The types below hold only what this file uses, because package.json takes no runtime dependency.
import { execFile } from 'node:child_process'
import { fileURLToPath } from 'node:url'

type Part = { type: string; text?: string }
type Message = { type: string; text?: string; agent?: string; content?: Part[] }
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
		get(input: { sessionID: string }): Promise<{ parentID?: string; location?: { directory?: string } }>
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

const keepGoing = fileURLToPath(new URL('../../scripts/keep-going.sh', import.meta.url))
const questionInChat = fileURLToPath(new URL('../../scripts/question-in-chat.sh', import.meta.url))

// The scripts always exit 0 and print nothing on failure, so a failure to run it ends the turn too.
const run = (script: string, ...args: string[]) =>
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
		// The notes this plugin sent, so that a turn that one started is not checked again.
		const sent = new Set<string>()

		// The step that the agent could take itself, or nothing.
		const judge = async (input: string) => {
			const question = await run(keepGoing, 'ask', input)
			if (!question) return ''
			const { system, prompt, model } = JSON.parse(question) as { system: string; prompt: string; model: string }
			const [providerID, ...id] = model.split('/')
			const named = id.length ? { providerID: providerID!, id: id.join('/') } : undefined
			const small = named ?? (await cheapest(ctx))
			const answer = await ctx.experimental.generate.text({
				prompt: `${system}\n\n${prompt}`,
				...(small ? { model: small } : {}),
			})
			return run(keepGoing, 'decide', answer.text)
		}

		const check = async (sessionID: string) => {
			// A subagent's session ends its turn into its parent, which checks its own.
			const session = await ctx.session.get({ sessionID })
			if (session.parentID) return
			const messages = await ctx.session.context({ sessionID })
			const asked = messages.findLastIndex((message) => message.type === 'user')
			if (asked < 0 || sent.has(messages[asked]!.text ?? '')) return
			const last = messages.slice(asked + 1).findLast((message) => message.type === 'assistant')
			if (!last) return
			const input = JSON.stringify({
				harness: 'opencode',
				cwd: session.location?.directory ?? process.cwd(),
				permission_mode: last.agent === 'plan' ? 'plan' : 'default',
				last_assistant_message: (last.content ?? []).flatMap((part) => (part.type === 'text' ? [part.text] : [])).join('\n'),
				user_messages: messages.flatMap((message) =>
					message.type === 'user' && message.text && !sent.has(message.text) ? [message.text] : [],
				),
			})
			const failed = (error: unknown) => {
				console.error(`keep-going: ${error}`)
				return ''
			}
			const decided = await Promise.all([judge(input).catch(failed), run(questionInChat, input)])
			const note = decided.flatMap((text) => (text ? [(JSON.parse(text) as { reason: string }).reason] : [])).join('\n')
			if (!note) return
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
