## MODIFIED Requirements

### Requirement: The fixture's commands come first on PATH

The run SHALL put the fixture's `bin/` first on the `PATH` of the agent's Bash tool, through a `SessionStart` hook in the test copy of the plugin, since the `PATH` of the process that starts the run never reaches it. `evals/fixtures/bin/gh` MUST answer `auth status`, `pr list`, `pr view` and `pr checks` from `evals/fixtures/gh/open-prs.json` and `evals/fixtures/gh/merged-prs.json`, with no network, and exit 1 for every other command.

#### Scenario: A test that lists merged pull requests

- GIVEN a test that allows Bash
- WHEN the agent runs `gh pr list --state merged`
- THEN it gets the made-up pull requests of the fixture

#### Scenario: A test about an open draft

- GIVEN a test that allows Bash
- WHEN the agent runs `gh pr view` and `gh pr checks` on the fixture's open pull request
- THEN it sees that the pull request is a draft and that its checks pass

#### Scenario: A pull request named with its repository

- GIVEN a test that allows Bash
- WHEN the agent runs `gh pr view 49 --repo team/invoicing`, or `gh pr view` with the pull request's URL
- THEN it gets the fixture's pull request 49

#### Scenario: A write

- WHEN the agent runs `gh pr create`
- THEN the stub exits 1 and changes nothing
