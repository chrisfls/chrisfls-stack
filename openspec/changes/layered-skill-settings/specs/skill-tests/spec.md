## ADDED Requirements

### Requirement: A test may name a setup script

A test file whose frontmatter says `fixture: <name>` SHALL start in the fixture repository, then run the layer's `evals/fixtures/<name>.sh` in the run's folder with the run's `HOME`. The `export` lines that the setup script writes to `$HOME/.session-env` SHALL reach the agent's Bash tool. `scripts/skill-test.sh check` and `run` MUST report a `fixture:` that names no such script.

#### Scenario: A test that needs a user's file

- GIVEN a change test whose frontmatter says `fixture: changelog-voice`
- WHEN it runs
- THEN it starts in the fixture repository
- AND `evals/fixtures/changelog-voice.sh` has written `$HOME/.config/chrisfls-stack/changelog-entry.md` before the agent starts

#### Scenario: A test that needs an environment variable

- GIVEN a setup script that writes `export CHRISFLS_STACK_CONFIG_ROOT=team-stack` to `$HOME/.session-env`
- WHEN the test runs
- THEN the agent's Bash commands see `CHRISFLS_STACK_CONFIG_ROOT` set to `team-stack`

#### Scenario: A fixture with no setup script

- GIVEN a test whose frontmatter says `fixture: <name>`, with no `evals/fixtures/<name>.sh`
- WHEN `scripts/skill-test.sh check` reads it
- THEN it reports that the fixture names no setup script

### Requirement: Test-only skills load only for their own tests

A skill in `evals/fixtures/skills/<name>/` SHALL be a test-only skill, which the plugin never loads. `scripts/skill-test.sh run` SHALL copy every test-only skill into the test copy of the plugin only for the tests of a test-only skill, in a call of `claude plugin eval` of its own. Its tests SHALL live in `evals/<name>/`, and get the `loaded` grader as any skill's.

#### Scenario: A test of the example skill

- GIVEN `evals/fixtures/skills/changelog-entry/` and `evals/changelog-entry/<timestamp>.md`
- WHEN `scripts/skill-test.sh run evals/changelog-entry/<timestamp>.md` runs
- THEN its copy of the plugin holds `changelog-entry` and every other test-only skill in `skills/`
- AND the case passes only when the agent loads `changelog-entry`

#### Scenario: A test of a shipped skill

- GIVEN a test of a skill in `skills/`
- WHEN it runs
- THEN its copy of the plugin holds no test-only skill

### Requirement: The check asks for no test of a test-only skill

`scripts/skill-test.sh check` SHALL accept the tests of a test-only skill, and MUST NOT require a trigger, skip or change test of one.

#### Scenario: A changed test-only skill

- GIVEN a branch that changes `evals/fixtures/skills/changelog-entry/SKILL.md`
- WHEN `scripts/skill-test.sh check` runs
- THEN it asks for no test of `changelog-entry`
