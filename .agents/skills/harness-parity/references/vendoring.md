# Repositories that vendor this one

A repository that vendors this plugin as a submodule, such as a layer plugin, keeps two things in step with it. Redo each after changing its source here, and after each update of the submodule there.

- The adapter: `scripts/install-adapter.sh <layer plugin root>` copies it unchanged. After changing `index.ts`, `amp/index.ts`, `hooks/hooks.json`, `scripts/skills.sh`, `scripts/session-context.sh`, `scripts/skill-config.sh` or `scripts/read-refused-skill.sh`, rerun it in each layer plugin. `--check` reports copies that are out of date.
- The repository skills: `scripts/link-repository-skills.sh <repository root> <submodule path>` links each of them from that repository's `.agents/skills/`, because neither harness reliably finds skills inside a submodule, and then links every entry of `.agents/skills/` from `.claude/skills/`. Both harnesses follow symlinked skill folders, through more than one link. Run it against the submodule the repository vendors directly, whose own links already cover what that one vendors. `--check` reports links that are missing or broken.

A layer plugin that should load in Codex and Antigravity needs its own `.codex-plugin/plugin.json`, `.antigravity-plugin/plugin.json` and root `hooks.json`, because `install-adapter.sh` copies none of them. Run `scripts/codex-skill-policy.sh <layer plugin root>` there after changing which of its skills are hidden. ⚠️ No layer plugin has been tested in either harness.

A layer plugin loads in OpenCode 2 the same way this plugin does, with its `skills/` folder under `"skills"` and its `session-context.md` under `"instructions"` in the user's config. The note in this plugin's `opencode/hidden-skills.md` covers hidden skills of every plugin, so a layer plugin needs none of its own. ⚠️ No layer plugin has been tested in OpenCode.
