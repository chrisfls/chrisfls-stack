# Tasks

## 1. Proposal

- [x] 1.1 Write this change's proposal, design, tasks and spec delta, with the decisions the maintainer settled.

## 2. Convention

- [x] 2.1 Add the "Settings that stack" section to `.agents/skills/override-skills/SKILL.md`, keeping its body under 3,000 characters.
- [x] 2.2 Write `.agents/skills/override-skills/references/layered-settings.md`: the format, the skill's Settings section, the reading lines to copy, and where the user's file is, and why it holds only what the user chose.
- [x] 2.3 Add the settings section and its table row to `docs/Building-on-it.md`, with the `changelog-entry` example, and add the new reference to the page's `covers:` line.

## 3. Tests

- [x] 3.1 Add the example as test-only skills, `changelog-entry` and a layer's override of it, `team-changelog`, that sets `Sections`, in `evals/fixtures/skills/`, and a setup script, `evals/fixtures/changelog-voice.sh`, that writes a user's file that sets `Voice`. Extend `scripts/skill-test.sh` to load test-only skills only for their own tests, and to run a setup script that a test's `fixture:` names.
- [x] 3.2 Write a feature change test, `evals/changelog-entry/20261221T1740Z.md`, in which the agent adds a changelog entry and uses the layer's sections, the user's voice and the default file.
- [x] 3.3 Write a second case with no `Voice` anywhere, `evals/changelog-entry/20261221T1741Z.md`: the agent asks for it, and writes nothing to the user's file before the user answers.
- [x] 3.4 Write a feature change test of `override-skills`, `evals/override-skills/20261221T1740Z.md`, in which a skill author asks how a layer sets only some settings and each user the rest.
- [x] 3.5 Write a feature change test, `evals/changelog-entry/20261222T2108Z.md`, in which `CHRISFLS_STACK_CONFIG_ROOT` renames the folder and the user's file changes a step.
- [x] 3.6 Run the four on Haiku at low effort, as `skill-tests` says, and list the results in a pull request comment.

## 4. After the merge

- [ ] 4.1 Archive this change, and publish the wiki with `scripts/publish-wiki.sh`.
