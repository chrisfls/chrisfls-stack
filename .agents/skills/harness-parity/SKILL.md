---
name: harness-parity
description: Use when a change touches how the plugin works in Amp, Claude Code, Codex, Antigravity or OpenCode, such as an adapter, a manifest, a hook, the session context, a skill's frontmatter, a skill that names a tool, UI or path of a harness, or a repository that vendors this one.
---

# Harness parity

Amp is the main harness. Claude Code is the second, on its own or inside T3 Code, Paseo or Orca. Codex CLI and Antigravity also load the plugin, from their own manifests, and OpenCode 2 from the user's config. Support no other harness, and no OpenCode 1, which ignores `disable-model-invocation`.

Every harness must behave the same way. They do not need to use the same mechanism.

Read the file in this skill's `references/` folder that the change needs:

- An adapter, a manifest, a hook, the session context, hidden skills (`disable-model-invocation`, or Codex's `agents/openai.yaml`), where skills register, `AGENTS.md` or repository skills: `references/skill-delivery.md`.
- A repository that vendors this one, or a change to what it copies or links: `references/vendoring.md`.
- An adapter, a manifest, a hook, the session context or the loading of `AGENTS.md`, once it is made, to confirm it reaches each harness, and to add a check of a harness: `references/harness-test.md`.

## Skills

- Write each step with tools that work in every harness, such as Git and `gh`.
- Name a harness, its tools or its UI only in `skills/harnesses`. A step that needs a harness's own tool names the operation and points at that skill, so that no other skill steers an agent toward a harness it is not running in.
  - When the user asks for a change in one harness's terms, such as an Amp Space, write it in terms that hold in every harness, such as a group of threads, and keep the harness's term in its file under `skills/harnesses/references/`.
  - Each harness has its own file there, with an entry for every operation under the same headings. Add a new operation to every file, with a fallback where a harness lacks the feature, such as a local URL where there is no portal.
  - Mark an entry that no source or test confirmed with ⚠️.
  - Give Amp separate entries for an orb and a runner when the step differs, because an orb's checkout belongs to its thread alone, and a runner's checkouts are shared.
  - A layer plugin may name a harness in a sub-bullet for its own facts that differ by harness, such as which MCP server reaches a service.
- Only `name` and `description` are required in a `SKILL.md`. Claude Code-only frontmatter, such as `model`, `context: fork` or `paths`, is allowed only when the skill still behaves correctly in the other harnesses, which ignore it.
- Do not depend on Claude Code's syntax that runs a command as a skill loads, an exclamation mark before a command in backquotes. Tell the agent to run the script instead. Never write that syntax in a skill, not even as an example: Claude Code tries to run it, and the skill fails to load when the command is not allowed.
- A skill that hands work to a subagent gives it everything it needs in the prompt, including the path of any worker instructions. Never put main-agent-only behavior in a file that subagents also load, because they would follow it too.

## Checking a change

- Test what the model decides, such as whether a skill triggers or changes the outcome, only in Claude Code, as the `skill-tests` repository skill says. Never run such a test with a real model in another harness.
- Test what the plugin and the harness do, such as the skills list, the session context and the hooks, with `scripts/harness-test.sh`. It may start Claude Code, Codex, Antigravity and OpenCode on the host, because a stand-in answers in place of the model, at no cost. In Amp, check only that the plugin installs and its skills register.
- Where a stand-in model can answer the question, prefer it to a real one, and report its pass with no ⚠️ for using it.
- Run every check that starts a real model in an isolated environment, such as an orb or the eval sandbox, not directly on the host. An orb sees only what is in Git or in Amp's hosted repositories, which also shows whether the change reaches it.
