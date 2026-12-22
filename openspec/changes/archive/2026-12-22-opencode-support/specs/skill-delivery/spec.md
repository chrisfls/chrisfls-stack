## MODIFIED Requirements

### Requirement: Every harness loads the same skills

The plugin SHALL load every skill in `skills/` in Claude Code, Amp, Codex, Antigravity and OpenCode 2, from the same files. Every skill SHALL live in `skills/<name>/`, which each harness registers without a list in its manifest.

#### Scenario: A skill is added

- GIVEN a new `skills/<name>/SKILL.md`
- WHEN the plugin loads in any of the five harnesses
- THEN the agent can load that skill there

#### Scenario: A nested skill is listed

- GIVEN a listed skill put in another skill's folder, at `skills/<parent>/<name>/SKILL.md`
- WHEN `scripts/check-placement.sh` runs
- THEN it fails and says to move the skill to `skills/<name>/`

## ADDED Requirements

### Requirement: OpenCode loads from the user's config

OpenCode 2 has no manifest or hook to read, so the plugin SHALL reach it from the user's `opencode.jsonc`. The config SHALL name the `skills/` folder under `"skills"`, and `session-context.md` and `opencode/hidden-skills.md` under `"instructions"`. The note SHALL say to load a hidden skill with the skill tool by its ID, and only where a skill or the user names it. The plugin SHALL NOT support OpenCode 1, which ignores `disable-model-invocation`.

#### Scenario: OpenCode lists the skills

- GIVEN the plugin's `skills/` folder under `"skills"` in OpenCode 2's config
- WHEN a session starts
- THEN the model's skill list holds the listed skills, and no hidden skill or command

#### Scenario: A hidden skill is named in OpenCode

- GIVEN the plugin's two instruction files under `"instructions"` in OpenCode 2's config
- WHEN a session starts and a skill names a hidden skill as `[[skill:<name>]]`
- THEN the agent loads it with the skill tool, by the ID `<name>`
