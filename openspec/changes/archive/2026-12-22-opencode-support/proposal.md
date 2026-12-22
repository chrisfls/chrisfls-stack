# Load the skills in OpenCode

## Why

The plugin loads in Claude Code, Amp, Codex and Antigravity. Issue #109 asks for OpenCode too. OpenCode 2 already reads `SKILL.md` folders, keeps a skill with `disable-model-invocation: true` out of the model's skill list, and loads any skill by its ID with its skill tool. It also reads instruction files named in its config. So the skills need no change, and the plugin needs no code for it. What OpenCode lacks is a way to find this plugin's folders, and the note that says how to open a hidden skill.

## What changes

- `opencode/hidden-skills.md` holds the note for OpenCode: `[[skill:<name>]]` means loading that skill with the skill tool by its ID, though the skills list leaves it out.
- The README tells the user to clone the repository and add three entries to OpenCode's config: the `skills/` folder under `"skills"`, and `opencode/hidden-skills.md` and `session-context.md` under `"instructions"`. It gives the update and removal steps.
- `skills/harnesses` tells the agent how to recognize OpenCode, with a reference file that covers every operation.
- `harness-parity` and its references describe how OpenCode delivers skills, and how to check a change in it. `harness-parity` no longer says to support no other harness than the four.
- The docs and manifests that list the supported harnesses list OpenCode too.

OpenCode 1 is not supported. It ignores `disable-model-invocation`, so it would list every hidden skill, which costs the context that hidden skills exist to save.

## Impact

- Capability `skill-delivery`: the requirement that named four harnesses now names five, and a new requirement says how OpenCode gets the plugin. See the delta.
- No script, hook or generated file changes, and no new dependency.
- An add-on that vendors this plugin loads in OpenCode through the same three config entries for its own clone. This change does not add a tool that writes them.
