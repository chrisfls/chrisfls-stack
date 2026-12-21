# Tasks

## 1. Proposal

- [x] 1.1 Write this change's proposal, design, tasks and spec delta, with the decisions the maintainer settled.

## 2. Convention

- [ ] 2.1 Add the "Settings that stack" section to `.agents/skills/override-skills/SKILL.md`, keeping its body under 3,000 characters.
- [ ] 2.2 Write `.agents/skills/override-skills/references/layered-settings.md`: the format, `references/settings.md`, the reading lines to copy, and why the user's file holds only what the user chose.
- [ ] 2.3 Add the settings section and its table row to `docs/Building-on-it.md`, with the `changelog-entry` example, and add the new reference to the page's `covers:` line.

## 3. Tests

- [ ] 3.1 Add a fixture with `changelog-entry`, a layer's override of it that sets `Sections`, and a user's file that sets `Voice`. ⚠️ Not checked yet: whether `scripts/skill-test.sh` can load a skill from a fixture and point `XDG_CONFIG_HOME` at a fixture folder. Extend it if it cannot.
- [ ] 3.2 Write a feature change test, in which the agent adds a changelog entry and uses the layer's sections, the user's voice and the default file. ⚠️ Its folder under `evals/` depends on what 3.1 finds, because `changelog-entry` is not a skill of the plugin, and the script adds a `loaded` grader for the skill it names.
- [ ] 3.3 Write a second case with no `Voice` anywhere: the agent asks for it and offers to save it in the user's file, and writes nothing to that file before the user answers.
- [ ] 3.4 Run both on Haiku at low effort, as `skill-tests` says, and list the results in a pull request comment.

## 4. After the merge

- [ ] 4.1 Archive this change, and publish the wiki with `scripts/publish-wiki.sh`.
