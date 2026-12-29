// Amp adapter. Registers every skill listed by scripts/skills.sh, from the folder it gives. A
// hidden skill stays out of the model's skills list and loads by its qualified name. Each command
// skill gets a command palette entry, as Claude Code's /<plugin>:<name> does. The plugin's session
// context, from scripts/session-context.sh, joins the first message of each thread, as Claude
// Code's SessionStart hook adds it to each session, unless Amp's user-level AGENTS.md already holds it.
// A runner thread's first turn can start before its plugins are ready, so that no plugin hook runs for
// it, while Amp reads that file for every thread: a user can put the context there to reach that turn.
// When a turn ends, scripts/remind-temporary-names.sh checks the files it changed, as Claude Code's
// PostToolUse hook does after each write, and scripts/keep-going.sh reads the last message, as its Stop hook
// does, when the user turned it on, with Amp's own small model in place of a CLI. In a project with a panel,
// that scripts/panel.sh finds, the first message of each thread also gets the line about it, and
// scripts/question-to-panel.sh checks the last message of each turn for a question left in the chat, as Claude
// Code's other Stop hook does. Both print nothing without a panel. A layer plugin's copy of this adapter has
// none of the three scripts, so it skips their checks, and each note comes once. In an orb with the key to a panel on
// a server, a webhook wakes the thread when the user replies there, and scripts/panel.sh reads the reply.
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

	const project = amp.system.workspaceRoot ? amp.helpers.filePathFromURI(amp.system.workspaceRoot) : '/'

	// Claude Code's PostToolUse hook reminds the agent after each write to a design document that
	// lacks a list of temporary names, and its Stop hooks send the agent back when it stopped on a
	// step it could take, or left a question in the chat that belongs in the panel. Amp's adapter runs
	// the three checks when a turn ends, and sends what they print once as a follow-up message.
	const executable = (path: string) =>
		access(path, constants.X_OK).then(
			() => true,
			() => false,
		)
	const remind = `${root}scripts/remind-temporary-names.sh`
	const canRemind = await executable(remind)
	const keepGoing = `${root}scripts/keep-going.sh`
	const canKeepGoing = await executable(keepGoing)
	const askInPanel = `${root}scripts/question-to-panel.sh`
	const canAskInPanel = await executable(askInPanel)
	const textOf = (message: ThreadMessage | undefined) =>
		(message?.content ?? []).flatMap((block) => (block.type === 'text' ? [block.text] : [])).join('\n')
	const sent = new Set<string>()
	// scripts/keep-going.sh says what to ask, which is nothing while the check is off, and turns the answer
	// into the note, or nothing.
	const judge = async (input: string, ctx: { ai: PluginAPI['ai'] }) => {
		const asked = (await amp.$`${keepGoing} ask ${input}`).stdout.trim()
		if (!asked) return ''
		const { system, prompt, model, effort } = JSON.parse(asked)
		const chosen = model ? { model: model as PluginAIModel, reasoningEffort: effort } : {}
		const answer = await ctx.ai.generate({ system, prompt, ...chosen })
		const decided = (await amp.$`${keepGoing} decide ${answer}`).stdout.trim()
		return decided ? (JSON.parse(decided).reason as string) : ''
	}
	if (canRemind || canKeepGoing || canAskInPanel) amp.on('agent.end', async (event, ctx) => {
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
		const first = !sent.has(event.message.trim())
		const last = textOf(event.messages.filter((message) => message.role === 'assistant').at(-1))
		if (canKeepGoing && first) {
			const earlier = await ctx.thread.messages({ from: 'end', limit: 20 }).catch(() => [])
			const typed = earlier
				.filter((message) => message.role === 'user')
				.map(textOf)
				.filter((text) => text.trim() && !sent.has(text.trim()))
			const input = JSON.stringify({
				harness: 'amp',
				last_assistant_message: last,
				user_messages: typed.length ? typed : [event.message],
			})
			const note = await judge(input, ctx).catch((error) => {
				amp.logger.log(`keep-going: ${error}`)
				return ''
			})
			if (note) notes.push(note)
		}
		if (canAskInPanel && first) {
			const turn = JSON.stringify({ cwd: project, last_assistant_message: last })
			const left = (await amp.$`${askInPanel} ${turn}`).stdout.trim()
			if (left) notes.push(JSON.parse(left).reason)
		}
		if (!notes.length) return
		const userMessage = notes.join('\n')
		sent.add(userMessage.trim())
		return { action: 'continue', userMessage, maxContinuations: 1 }
	})

	// Each load must register the webhook again, before Amp hands over what woke the orb. Its body is never read, because
	// anyone with the address can send one.
	const thread = process.env.AMP_THREAD_ID
	const panel = `${root}scripts/panel.sh`
	if (thread && process.env.CHRISFLS_STACK_PANEL && (await executable(panel))) {
		const run = (command: string, argument: string) =>
			amp.$`env -C ${project} AMP_CURRENT_THREAD_ID=${thread} ${panel} ${command} ${argument}`
		try {
			const { url } = await amp.createWebhook({
				key: `panel-${thread}`,
				handler: async (_event, ctx) => {
					const replies = await run('replies', '')
					// Amp calls again after an error, for an hour.
					if (replies.exitCode !== 0) throw new Error(replies.stderr)
					const content = replies.stdout.trim()
					if (!content) return
					await ctx.thread.append([{ type: 'user-message', content }])
					await run('replies', 'read')
				},
			})
			await run('webhook', url)
		} catch (error) {
			amp.logger.log(`${plugin}: no webhook for the panel: ${error}`)
		}
	}

	const context = (await amp.$`${root}scripts/session-context.sh amp`).stdout.trim()
	const started = new Set<string>()
	amp.on('agent.start', async (event) => {
		if (started.has(event.thread.id)) return {}
		started.add(event.thread.id)
		const guidance = await readFile(userGuidance, 'utf8').catch(() => '')
		const panel = (await amp.$`${root}scripts/session-context.sh amp-panel ${project}`).stdout.trim()
		const content = [guidance.includes(context) ? '' : context, panel].filter(Boolean).join('\n')
		return content ? { message: { content } } : {}
	})
}
