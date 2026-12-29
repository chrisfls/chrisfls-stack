# How each harness delivers skills

For which visibility to give a skill, and where it lives, load `writing-skills`.

## Hidden skills

`disable-model-invocation: true` hides a skill in Claude Code, Amp and Antigravity: the model does not pick it on its own. Other skills name it as `[[skill:<name>]]`, without a plugin, because names are unique across the stack. Each plugin's session context defines that form for its own skills.

- Claude Code: the agent reads the skill's `SKILL.md` by path, and never calls the Skill tool for it. The Skill tool refuses each hidden skill that Claude Code registers, and tells the agent not to do its work by other means, which agents obey. A qualified name, `<plugin>:<name>`, draws that call, so the note sends one to the path only when the skills list leaves it out. A listed skill still loads through the Skill tool.
- Amp: the adapter registers hidden skills with `listed: false`, so the skill tool still loads them by name. The note says so, because otherwise the model takes a skill missing from its list for one that is not installed.
- Codex ignores the frontmatter field. It leaves a skill out of the model's list when `<folder>/agents/openai.yaml` sets `policy: allow_implicit_invocation: false`. `scripts/codex-skill-policy.sh` writes that file for each hidden skill and removes it from a listed one, and `check-sync.sh` runs it with `--check`. Run it after changing a skill's visibility. The agent reads a hidden skill by path, from the same note as in Claude Code.
- Antigravity honors the frontmatter field, and gets the same note as Claude Code, so the agent reads a hidden skill by path.
- OpenCode 2 reads the field as `autoinvoke: false`, which keeps the skill out of the model's list, and its skill tool still loads the skill by ID. OpenCode 1 ignores the field, so it is not supported. The note is `opencode/hidden-skills.md`, which says to load a hidden skill with the skill tool.

## Registration and commands

- Every skill lives in `skills/<name>/`, which Claude Code and Antigravity register by themselves. Their manifests list no skill folders, and `scripts/check-placement.sh` fails when one does. The Amp adapter registers each skill from the folder that `scripts/skills.sh` gives.
- Codex registers every `SKILL.md` under `skills/`, from `"skills": "./skills/"` in `.codex-plugin/plugin.json`.
- OpenCode 2 has no manifest to read. The user's `opencode.jsonc` lists the plugin's `skills/` folder under `"skills"`, and OpenCode finds each `<name>/SKILL.md` under it, with the folder name as the skill's ID. A user calls a skill with `@<name>` in a prompt.
- Antigravity offers each skill it registers as `/<name>`, unless the skill sets `disable-slash-command: true`. It ignores `user-invocable`, so every skill that sets `user-invocable: false` also sets `disable-slash-command: true`, and `scripts/check-placement.sh` fails when one field lacks the other.
- Codex reads `.claude-plugin/marketplace.json` too, so one marketplace entry serves both harnesses.
- Users can call each skill that does not set `user-invocable: false` as a command. Claude Code offers `/<plugin>:<name>`, and the Amp adapter adds a command palette entry. `scripts/skills.sh` reports which skills are commands.

## Session context

`scripts/session-context.sh` prints what each session starts with. Claude Code's SessionStart hook in `hooks/hooks.json` runs it, and the Amp adapter adds its output, with the `amp` argument, to the first message of each thread.

- First, when the plugin has hidden skills, a line that defines `[[skill:<name>]]` for that harness. In Claude Code it points at `<plugin root>/skills/<name>/SKILL.md`. Never give a glob such as `skills/**/<name>/` instead, because a small model drops the `**/` and reads a path that does not exist. The line also says to read a hidden skill only where something names it, because otherwise a name in the list loads its skill without the index. Keep the rest of the line short, because it costs tokens in every session.
- Then the plugin's `session-context.md`, when it exists. What belongs there: `stack-principles`.
- Then, in a project that has a panel, one line that names the hidden `panel` skill. The script finds the project from the hook's folder, or in Antigravity from `workspacePaths` on stdin. The Amp adapter asks for this line alone, with `amp-panel <folder>`, because the rest of the context may already be in the user's `AGENTS.md`. OpenCode doesn't get the line yet.
- The Amp adapter skips the context when Amp's user-level `~/.config/amp/AGENTS.md` already holds it. A runner thread's first turn can start before the plugins are ready, so no adapter runs for it, while that file reaches every turn.
- Codex runs the Claude Code hook from `hooks/hooks.json`, and sets `CLAUDE_PLUGIN_ROOT` for it, so it gets the Claude Code text. It runs a plugin hook only after the user trusts it in `/hooks`.
- OpenCode 2 runs no hook for it. The user's config lists `opencode/hidden-skills.md` and `session-context.md` under `"instructions"`, which OpenCode adds to the system prompt and re-reads when they change. A local server in place of the model showed both files in the request, and no hidden skill in the skills list.
- Antigravity reads hooks only from the root `hooks.json`, which runs the script from the plugin root with the `antigravity` argument. That mode wraps the same text in the JSON that Antigravity reads from a SessionStart hook's output.

The same hook, or the Amp adapter, also runs `scripts/skill-config.sh --register`, which prints nothing. It notes the plugin's folder for skill config, as `override-skills` says. OpenCode runs no hook, so its users run it once by hand. Never run it in a temporary copy of the plugin, whose folder is soon gone.

## After a refused skill

The session note alone does not stop every call: an agent that calls a hidden skill anyway is told by Claude Code not to do its work by other means, and gives it up. `scripts/read-refused-skill.sh` then tells it the file to read.

- Claude Code: a PostToolBatch hook in `hooks/hooks.json` adds that as `additionalContext`. Neither PreToolUse nor PostToolUseFailure fires for the refusal.
- Codex, Amp and OpenCode need nothing: Codex and OpenCode never refuse the read or the load described above, and Amp's skill tool loads a hidden skill. Codex ignores the PostToolBatch entry and still runs the other hooks.
- Antigravity: none, because no source showed that its skill tool refuses hidden skills. ⚠️
- Layer plugins: `scripts/install-adapter.sh` copies the script with the hook, and each copy answers only for its own plugin's skills.

## Reminders after a write

`scripts/remind-temporary-names.sh` reminds the agent to end a design document it wrote with a list of temporary names. It prints nothing for any other file, so it costs no context until it fires.

- Claude Code: a PostToolUse hook in `hooks/hooks.json`, after Write, Edit and MultiEdit, adds the reminder as `additionalContext`.
- Codex runs the same hook. The script also reads the paths of an `apply_patch`, but no run has confirmed that the hook's matcher catches that tool. ⚠️
- Amp: the adapter checks the files that a turn changed when the turn ends, and sends the reminder once as a follow-up message, because Amp documents no way to add context to a tool's result.
- Antigravity: none, because no source confirmed its tool names, or that it runs a PostToolUse hook. The rule in the skill covers it alone.
- OpenCode: none, because the plugin has no OpenCode code to run one. The rule in the skill covers it alone.
- Layer plugins: `scripts/install-adapter.sh` copies the hook and the adapter but not the script, so each runs the script only when its plugin has it. Copying the script too would remind the agent once for each installed plugin.

## At the end of a turn

`scripts/keep-going.sh` sends the agent back, once a turn, when it leaves a step waiting for the user that it could take itself. The note says that a hook sent it, not the user, and names the `continue-if-safe` skill by its path, whose rules the agent then follows. It is off until the user runs the `keep-going` command, which writes the choice to one file that the script reads each time, in every harness. While it is off, the script exits first, so it starts no model and adds nothing to the conversation. An adapter never checks the choice itself. It asks a small model through the harness's own sign-in, which `CHRISFLS_STACK_KEEP_GOING_MODEL_<HARNESS>` replaces, and reads each harness's own input and transcript.

- Claude Code: a Stop hook in `hooks/hooks.json` returns `"decision": "block"` with the step, after `claude -p --safe-mode`. Live sessions confirmed it.
- Codex runs the same hook. Its input holds a `turn_id`, which Claude Code's does not, and that selects `codex exec` with hooks and plugins off. A real call confirmed the judge, and a run with a stand-in model confirmed the loop. The judge gets a model catalog entry with no tool that runs code or starts agents, and a read-only sandbox.
- Antigravity: a `Stop` hook in the root `hooks.json`, which must answer `"decision": "continue"`. Its input holds no last message, so the script reads the transcript. The judge is `agy -p` with an agent that has no tools, and `CHRISFLS_STACK_KEEP_GOING=off`, because hooks run in `agy -p` too. The script deletes the conversation `agy` saves for the judge, by its id, and its log folder. A real call confirmed both.
- Amp: the adapter's `agent.end` handler runs `keep-going.sh ask`, calls `ctx.ai.generate`, runs `keep-going.sh decide`, and returns `action: 'continue'` with the note. Real threads confirmed it. A `maxTokens` cap made Amp's classifier fail, so the call sets none.
- OpenCode: `opencode/keep-going/`, a plugin that the user's config names, runs in the `experimental.idle` session hook, runs the same two commands around `ctx.experimental.generate.text`, and prompts the session, which `opencode run` waits for. It asks the cheapest priced model of the default model's provider. OpenCode 2.6.6 with stand-in models confirmed it.

`scripts/question-in-chat.sh` runs beside it, and sends the agent back, once a turn, when its last message leaves a question in the chat. It asks no model. In a project with a panel it names the panel. Without one it names the harness's question tool, but only for a user who turned `save-your-questions` on, with `setup-stack` or a layer's session context, and only when the agent has that tool and a user to answer. On one question both scripts may answer, so the note of `keep-going.sh` leaves where to ask to the rules for questions. How it knows, and runs that confirmed it with a stand-in model:

- Claude Code: the session's transcript lists its tools and what its hooks gave it. The files that `setup-instructions.sh status` names, and the project's own, hold the rest, because the transcript does not always. An entrypoint that starts with `sdk-` has no user.
- Codex: the same, from its own records, whose `source` is `exec` without a user. Confirmed in `codex app-server`. Codex asks the user to trust the hooks again after each change to the plugin.
- Antigravity: its transcript lists neither, so only the files count, and those of the session context of each installed plugin. Its agents always have `ask_question`. `agy -p`, which shows only on the command line, has no user.
- OpenCode: only the files count, and its agents always have `question`. The Keep going plugin runs the script, and joins the two notes. Nothing shows a run without a user, so the note says to leave the question in the reply when the tool fails.
- Amp has no question tool, so without a panel its replies keep their questions. The adapter joins the two notes into one message.
- Layer plugins: as for the reminder, only the plugin that holds a script runs it.

## Repository files

- Keep repository rules in `AGENTS.md`, which Amp reads. Claude Code reads `CLAUDE.md` instead, so keep `CLAUDE.md` as the single line `@AGENTS.md`.
- Keep repository skills in `.agents/skills/`, which Amp reads. Claude Code reads only `.claude/skills/`, so that folder holds a link to each of them and nothing else, made by `scripts/link-repository-skills.sh`. Amp lists a skill that it finds in both folders once, from `.agents/skills/`.
- Keep logic in `scripts/`. The harness adapters only call it: `.claude-plugin/` and `hooks/` for Claude Code, `amp/` for Amp, `.codex-plugin/` for Codex, `.antigravity-plugin/` and `hooks.json` for Antigravity, and `opencode/` for OpenCode, which holds a note and the Keep going plugin, both named by the user's config.
- Codex reads `AGENTS.md` in a repository, the global `${CODEX_HOME:-~/.codex}/AGENTS.md`, and repository skills in `.agents/skills/`. Antigravity reads `AGENTS.md` in a repository. `codex debug prompt-input` and an `agy -p` run confirmed each.
