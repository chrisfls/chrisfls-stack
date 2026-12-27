// Amp adapter. Registers every skill listed by scripts/skills.sh, from the folder it gives. A
// hidden skill stays out of the model's skills list and loads by its qualified name. Each command
// skill gets a command palette entry, as Claude Code's /<plugin>:<name> does. The plugin's session
// context, from scripts/session-context.sh, joins the first message of each thread, as Claude
// Code's SessionStart hook adds it to each session, unless Amp's user-level AGENTS.md already holds it.
// A runner thread's first turn can start before its plugins are ready, so that no plugin hook runs for
// it, while Amp reads that file for every thread: a user can put the context there to reach that turn.
// When a turn ends, scripts/remind-provisional-names.sh checks the files it changed, as Claude Code's
// PostToolUse hook does after each write. A layer plugin's copy of this adapter has no such script,
// so it skips the check, and the reminder comes once.
import type { PluginAPI } from '@ampcode/plugin'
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
	// lacks a list of provisional names. Amp's adapter checks the files of a turn when it ends,
	// and sends the reminder once as a follow-up message.
	const remind = `${root}scripts/remind-provisional-names.sh`
	const canRemind = await access(remind, constants.X_OK).then(
		() => true,
		() => false,
	)
	if (canRemind) amp.on('agent.end', async (event) => {
		if (event.status !== 'done') return
		const paths = new Set<string>()
		for (const { call, result } of amp.helpers.toolCallsInMessages(event.messages)) {
			if (result.status !== 'done') continue
			for (const uri of amp.helpers.filesModifiedByToolCall(call) ?? []) {
				paths.add(amp.helpers.filePathFromURI(uri))
			}
		}
		const reminders: string[] = []
		for (const path of paths) {
			const text = (await amp.$`${remind} ${path}`).stdout.trim()
			if (text) reminders.push(text)
		}
		if (!reminders.length) return
		return { action: 'continue', userMessage: reminders.join('\n'), maxContinuations: 1 }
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
