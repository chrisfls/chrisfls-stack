# Tasks

## 1. The convention

- [x] 1.1 Rewrite the section of `override-skills`, with its description, and write `references/skill-config.md`: openings, config files, what goes where, and the lines to copy
- [x] 1.2 Print a plugin's config folder, and whose config it wins over, from `scripts/session-context.sh`
- [x] 1.3 Describe it in `docs/Building-on-it.md` with the `changelog-entry` example
- [x] 1.4 In Amp, name a link that the adapter keeps to the running version's `config/`, and describe what differs in an orb

## 2. The test runner

- [x] 2.1 Load test-only skills, made-up layer plugins and a setup script in `scripts/skill-test.sh`
- [x] 2.2 Grant the Read tool by name

## 3. Tests

- [x] 3.1 `evals/changelog-entry/20261222T220501Z.md`: two layers and a user's file in a moved folder combine, with the top layer's line first
- [x] 3.2 `evals/changelog-entry/20261222T220502Z.md`: a user's file that tries to replace the skill changes only its openings
- [x] 3.3 `evals/changelog-entry/20261222T220503Z.md`: with no config, the agent asks for the opening that has no default
- [x] 3.4 `evals/override-skills/20261222T220504Z.md`: an author asks how each plugin brings its template and each developer their addenda
- [x] 3.5 `evals/override-skills/20261222T220505Z.md`: an author asks to let config drop a step
- [x] 3.6 Rerun every trigger and skip of the repository skills, since a description changed. No other test loads these skills.
- [x] 3.7 Check by hand with three separate plugins in Claude Code
- [x] 3.8 Check by hand in Amp, with no model: the plugins load, the links lead to the running version, and `AGENTS.md` keeps the right path after an update

## 4. After the merge

- [ ] 4.1 Archive this change on `master`, then publish the wiki
- [ ] 4.2 Rerun `install-adapter.sh` in each layer plugin that should have config, and refresh any copy of its session context in Amp's user-level `AGENTS.md`
