// Amp adapter. Registers every skill listed by scripts/skills.sh, from the folder it gives. A
// hidden skill stays out of the model's skills list and loads by its qualified name. Each command
// skill gets a command palette entry, as Claude Code's /<plugin>:<name> does. The plugin's session
// context, from scripts/session-context.sh, joins the first message of each thread, as Claude
// Code's SessionStart hook adds it to each session, unless Amp's user-level AGENTS.md already holds it.
// A runner thread's first turn can start before its plugins are ready, so that no plugin hook runs for
// it, while Amp reads that file for every thread: a user can put the context there to reach that turn.
// When a turn ends, scripts/remind-provisional-names.sh checks the files it changed, as Claude Code's
// PostToolUse hook does after each write, and scripts/keep-going.sh reads the last message, as its Stop hook
// does, when the user set CHRISFLS_STACK_KEEP_GOING, with Amp's own small model in place of a CLI. A layer
// plugin's copy of this adapter has neither script, so it skips both checks, and each note comes once.
import type { PluginAIModel, PluginAPI, ThreadMessage } from '@ampcode/plugin'
import { constants } from 'node:fs'
import { access, readFile } from 'node:fs/promises'
import { homedir } from 'node:os'
import { basename, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = fileURLToPath(new URL('..', import.meta.url))
const plugin = basename(root)
const userGuidance = join(homedir(), '.config', 'amp', 'AGENTS.md')

export default async function (amp: PluginAPI) {
	// As the other harnesses' session hook does, so that a skill's config is found in the version that runs.
	const register = await amp.$`${root}scripts/skill-config.sh --register`
	if (register.exitCode !== 0) amp.logger.log(`${plugin}: cannot note its folder: ${register.stderr}`)

	const result = await amp.$`${root}scripts/skills.sh`
	if (result.stderr) amp.logger.log(result.stderr)
	for (const line of result.stdout.split('\n')) {
		const [name, visibility, command, folder] = line.split('\t')
		if (!name || !folder) continue
		const hidden = visibility === 'hidden'
		await amp.registerSkill({ path: folder, listed: !hidden })
		if (command !== 'command') continue
		amp.registerCommand(
			name,
			{ title: `Use ${name}`, category: plugin, description: `Load the ${plugin}:${name} skill.` },
			async (ctx) => {
				await ctx.ui.insertPromptText(`Use the ${plugin}:${name} skill on `)
			},
		)
	}

	// Claude Code's PostToolUse hook reminds the agent after each write to a design document that
	// lacks a list of provisional names, and its Stop hook sends the agent back when it stopped on a
	// step it could take. Amp's adapter runs both checks when a turn ends, and sends what they print
	// once as a follow-up message.
	const executable = (path: string) =>
		access(path, constants.X_OK).then(
			() => true,
			() => false,
		)
	const remind = `${root}scripts/remind-provisional-names.sh`
	const canRemind = await executable(remind)
	const keepGoing = `${root}scripts/keep-going.sh`
	const canKeepGoing = Boolean(process.env.CHRISFLS_STACK_KEEP_GOING) && (await executable(keepGoing))
	const textOf = (message: ThreadMessage | undefined) =>
		(message?.content ?? []).flatMap((block) => (block.type === 'text' ? [block.text] : [])).join('\n')
	const sent = new Set<string>()
	// scripts/keep-going.sh says what to ask and turns the answer into the note, or neither.
	const judge = async (input: string, ctx: { ai: PluginAPI['ai'] }) => {
		const asked = (await amp.$`${keepGoing} ask ${input}`).stdout.trim()
		if (!asked) return ''
		const { system, prompt, model, effort } = JSON.parse(asked)
		const chosen = model ? { model: model as PluginAIModel, reasoningEffort: effort } : {}
		const answer = await ctx.ai.generate({ system, prompt, ...chosen })
		const decided = (await amp.$`${keepGoing} decide ${answer}`).stdout.trim()
		return decided ? (JSON.parse(decided).reason as string) : ''
	}
	if (canRemind || canKeepGoing) amp.on('agent.end', async (event, ctx) => {
		if (event.status !== 'done') return
		const notes: string[] = []
		if (canRemind) {
			const paths = new Set<string>()
			for (const { call, result } of amp.helpers.toolCallsInMessages(event.messages)) {
				if (result.status !== 'done') continue
				for (const uri of amp.helpers.filesModifiedByToolCall(call) ?? []) {
					paths.add(amp.helpers.filePathFromURI(uri))
				}
			}
			for (const path of paths) {
				const text = (await amp.$`${remind} ${path}`).stdout.trim()
				if (text) notes.push(text)
			}
		}
		// A turn that one of these notes started is not checked again.
		if (canKeepGoing && !sent.has(event.message.trim())) {
			const earlier = await ctx.thread.messages({ from: 'end', limit: 20 }).catch(() => [])
			const typed = earlier
				.filter((message) => message.role === 'user')
				.map(textOf)
				.filter((text) => text.trim() && !sent.has(text.trim()))
			// The script tells from the turn's tools whether anything changed.
			const tools = [...amp.helpers.toolCallsInMessages(event.messages)].flatMap(({ call }) => {
				const files = amp.helpers.filesModifiedByToolCall(call) ?? []
				return [
					{ name: call.tool, command: amp.helpers.shellCommandFromToolCall(call)?.command },
					...files.map((uri) => ({ name: 'FileChange', path: amp.helpers.filePathFromURI(uri) })),
				]
			})
			const input = JSON.stringify({
				harness: 'amp',
				last_assistant_message: textOf(event.messages.filter((message) => message.role === 'assistant').at(-1)),
				user_messages: typed.length ? typed : [event.message],
				tool_calls: tools,
			})
			const note = await judge(input, ctx).catch((error) => {
				amp.logger.log(`keep-going: ${error}`)
				return ''
			})
			if (note) notes.push(note)
		}
		if (!notes.length) return
		const userMessage = notes.join('\n')
		sent.add(userMessage.trim())
		return { action: 'continue', userMessage, maxContinuations: 1 }
	})

	const context = (await amp.$`${root}scripts/session-context.sh amp`).stdout.trim()
	if (!context) return
	const started = new Set<string>()
	amp.on('agent.start', async (event) => {
		if (started.has(event.thread.id)) return {}
		started.add(event.thread.id)
		const guidance = await readFile(userGuidance, 'utf8').catch(() => '')
		if (guidance.includes(context)) return {}
		return { message: { content: context } }
	})
}
