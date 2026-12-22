## MODIFIED Requirements

### Requirement: Tests run in a fixture repository

Every case that `scripts/skill-test.sh run` runs SHALL start in a copy of the fixture in `evals/fixtures/`, a made-up app in a Git repository, so that no test needs a scaffold of its own. A test file whose frontmatter says `fixture: none` MUST run its cases in an empty folder instead, and one that says `fixture: <name>` in a copy of `evals/fixtures/folders/<name>/`.

#### Scenario: A prompt that assumes a repository

- GIVEN a trigger case "Continue the work from my last session on the invoice export feature."
- WHEN `scripts/skill-test.sh run` runs it
- THEN the run starts in a Git repository with commits, and an `invoice-export` branch that holds work in progress
- AND the agent can read its files with Read, Glob and Grep

#### Scenario: A test about the plugin itself

- GIVEN `evals/<skill>.md` whose frontmatter says `fixture: none`
- WHEN its cases run
- THEN each starts in an empty folder

#### Scenario: A test that starts from files an earlier turn wrote

- GIVEN a test file whose frontmatter says `fixture: questions-file`
- WHEN its cases run
- THEN each starts in a folder that holds a copy of `evals/fixtures/folders/questions-file/`
- AND a name with no folder there stops the run with an error

#### Scenario: The check reads tests only

- GIVEN `evals/fixtures/`
- WHEN `scripts/skill-test.sh check` runs
- THEN it reports nothing about the files in it
