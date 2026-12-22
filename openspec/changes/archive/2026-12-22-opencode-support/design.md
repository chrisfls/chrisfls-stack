# Design

## Only OpenCode 2

OpenCode has two release lines. The `opencode-ai` package on npm is 1.x, and the current documentation and the `@opencode/cli` package are 2.x. Their plugin APIs differ, and 1.x plugins do not run in 2.x.

Only 2.x reads `disable-model-invocation`. Searching the 1.19.6 binary for the field finds nothing, while the 2.6.6 binary maps it to `autoinvoke: false`. With 1.x, the 50 skills would all reach the model's list. That breaks the plugin's context budget, so 1.x is out.

## Config, not a plugin

OpenCode's plugin API could run `scripts/session-context.sh` at the start of a session, as the Amp adapter does. The plugin stays smaller without one, because OpenCode already does each part itself:

- `"skills"` in the config names the plugin's `skills/` folder, and OpenCode finds each `<name>/SKILL.md` under it.
- `"instructions"` names files that OpenCode adds to the system prompt. It re-reads them when they change, so an update by `git pull` reaches a running session.
- The plugin API would be one more surface to keep in step with a release line that is still changing.

Alternatives:

- A plugin whose hook prints the session context. Rejected for the reasons above. It stays open if instruction files ever stop reaching subagents.
- Cloning into `~/.config/opencode/skills/`, which OpenCode scans by itself. Rejected: it would also pick up every other `SKILL.md` in the clone.
- Putting the OpenCode note in `session-context.md`. Rejected: Claude Code, Codex and Antigravity read that file too, and the note is wrong for them.

## The note is a file, not a mode of `session-context.sh`

The other harnesses get their note from a script that a hook or an adapter runs. An instruction file in OpenCode's config cannot run a command, so the note is a file of its own, `opencode/hidden-skills.md`, that the config names. It has no plugin name in it, because an OpenCode skill's ID is its folder name.

## Checked in OpenCode 2.6.6

An isolated `HOME` and `XDG_*` folders, a local server in place of a model, and the plugin cloned from this branch. The check starts no real model.

- The skill list held every skill of the plugin, 50 in all, and `autoinvoke` was false for each hidden skill.
- The request that reached the model listed only the eight listed skills, plus OpenCode's own two, and no hidden skill or command.
- The request held both instruction files, each after a line `Instructions from: <path>`.
- A call of the skill tool with the ID of a hidden skill, `chrisfls-mode`, returned its body in a `<skill_content>` block.
- The shell tool's environment held `OPENCODE=1` and `OPENCODE_SESSION_ID`, which `skills/harnesses` uses to recognize it.

## Open questions

- Whether a subagent that OpenCode starts receives the instruction files. The check covered the main agent only.
- Whether OpenCode 2 on Linux and Windows reads the same paths. The check ran on macOS.
