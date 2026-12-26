// OpenCode 2 plugin of chrisfls-stack, which the user's config names under "plugins". When a session's turn
// ends, it runs scripts/keep-going.sh, as Claude Code's Stop hook does, with the server's text generation
// in place of a CLI, and prompts the session with the note the script prints. It does nothing unless the
// user set CHRISFLS_STACK_KEEP_GOING. The model is the one CHRISFLS_STACK_KEEP_GOING_MODEL_OPENCODE names,
// as <provider>/<model>, or OpenCode's default.
//
// The types below hold only what this file uses, because package.json takes no runtime dependency.
import { execFile } from 'node:child_process'
import { fileURLToPath } from 'node:url'

type Part = { type: string; text?: string; name?: string; state?: { input?: Record<string, unknown> } }
type Message = { type: string; text?: string; agent?: string; content?: Part[]; snapshot?: { files?: string[] } }
type Event = { type: string; data: { sessionID: string } }
type Context = {
	event: { subscribe(options: { signal: AbortSignal }): AsyncIterable<Event> }
	session: {
		get(input: { sessionID: string }): Promise<{ parentID?: string }>
		context(input: { sessionID: string }): Promise<Message[]>
		prompt(input: { sessionID: string; text: string }): Promise<unknown>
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
			const answer = await ctx.experimental.generate.text({
				prompt: `${system}\n\n${prompt}`,
				...(id.length ? { model: { providerID: providerID!, id: id.join('/') } } : {}),
			})
			const decided = await run('decide', answer.text)
			if (!decided) return
			const note = (JSON.parse(decided) as { reason: string }).reason
			sent.add(note)
			await ctx.session.prompt({ sessionID, text: note })
		}

		const stop = new AbortController()
		void (async () => {
			for await (const event of ctx.event.subscribe({ signal: stop.signal })) {
				if (event.type !== 'session.execution.succeeded') continue
				await check(event.data.sessionID).catch((error) => console.error(`keep-going: ${error}`))
			}
		})().catch((error) => console.error(`keep-going: ${error}`))
		return () => stop.abort()
	},
}
