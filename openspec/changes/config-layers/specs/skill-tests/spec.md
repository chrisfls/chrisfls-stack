## ADDED Requirements

### Requirement: A test may name a setup script

A test file whose frontmatter says `fixture: <name>` SHALL start in the fixture repository, then run the layer's `evals/fixtures/<name>.sh` in the run's folder with the run's `HOME`. The `export` lines that the setup script writes to `$HOME/.session-env` SHALL reach the agent's Bash tool. `scripts/skill-test.sh check` and `run` MUST report a `fixture:` that names no such script.

#### Scenario: A test that needs a user's file

- GIVEN a change test whose frontmatter says `fixture: config-too-much`
- WHEN it runs
- THEN it starts in the fixture repository
- AND `evals/fixtures/config-too-much.sh` has written `$HOME/.config/chrisfls-stack/changelog-entry.md` before the agent starts

#### Scenario: A test that needs an environment variable

- GIVEN a setup script that writes `export CHRISFLS_STACK_CONFIG_ROOT="$HOME/notes/skill-config"` to `$HOME/.session-env`
- WHEN the test runs
- THEN the agent's Bash commands see `CHRISFLS_STACK_CONFIG_ROOT` with that path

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

### Requirement: A test may start with made-up layer plugins

A setup script of a test MAY write names of folders in `evals/fixtures/layers/` to `$HOME/.session-layers`, one per line. The session SHALL then start with the session context of each of those layer plugins, in that order, run from its own folder.

#### Scenario: Two layers, the top one first

- GIVEN a setup script that writes `my-stack` and `team-stack` to `$HOME/.session-layers`
- WHEN the test runs
- THEN the agent's context names the config folder of `my-stack`, then that of `team-stack`

#### Scenario: A test of a shipped skill with layers

- GIVEN a test of `know-your-audience` whose setup script writes `team-stack` to `$HOME/.session-layers`
- WHEN the test runs
- THEN the agent's context names the config folder of `team-stack`
- AND its copy of the plugin holds no test-only skill

### Requirement: Tests may read the plugin's files

`scripts/skill-test.sh run` SHALL grant the Read tool by name, so that a case that allows both Read and Bash can read the plugin's own files with either.

#### Scenario: A test that allows Bash

- GIVEN a test whose frontmatter allows Read and Bash
- WHEN the agent reads a file of the skill it loaded with the Read tool
- THEN the sandbox allows it

### Requirement: The check asks for no test of a test-only skill

`scripts/skill-test.sh check` SHALL accept the tests of a test-only skill, and MUST NOT require a trigger, skip or change test of one.

#### Scenario: A changed test-only skill

- GIVEN a branch that changes `evals/fixtures/skills/changelog-entry/SKILL.md`
- WHEN `scripts/skill-test.sh check` runs
- THEN it asks for no test of `changelog-entry`
