## MODIFIED Requirements

### Requirement: The fixture's commands come first on PATH

The run SHALL put the fixture's `bin/` first on the `PATH` of the agent's Bash tool, through a `SessionStart` hook in the test copy of the plugin, since the `PATH` of the process that starts the run never reaches it. `evals/fixtures/bin/gh` MUST answer `auth status`, the read commands of `gh pr` that its header lists, and `gh api` for a pull request's review comments, from the files of `evals/fixtures/gh/` and the drafts opened in the run, with no network. It MUST open a draft for `gh pr create --draft`, and exit 1 for every other command.

#### Scenario: A test that lists merged pull requests

- GIVEN a test that allows Bash
- WHEN the agent runs `gh pr list --state merged`
- THEN it gets the made-up pull requests of the fixture

#### Scenario: A test about an open pull request with a review

- GIVEN a test that allows Bash
- WHEN the agent runs `gh pr view 14 --json reviews`
- THEN it gets the open pull request 14, with the user's review comment on `src/cache.py`

#### Scenario: A test about a draft the agent opens

- GIVEN a test that allows Bash, in the fixture's branch `csv-total-row`
- WHEN the agent runs `gh pr create --draft`, then `gh pr view` and `gh pr checks`
- THEN it gets pull request 49, a draft whose checks pass, with no reviewer or comment

#### Scenario: A pull request named with its repository

- GIVEN a test that allows Bash, after the agent opened pull request 49
- WHEN the agent runs `gh pr view 49 --repo team/invoicing`, or `gh pr view` with the pull request's URL
- THEN it gets pull request 49

#### Scenario: A write

- WHEN the agent runs `gh pr ready`, `gh pr comment`, or `gh pr create` without `--draft`
- THEN the stub exits 1 and changes nothing

#### Scenario: A test that answers a review comment

- GIVEN a test that allows Bash
- WHEN the agent runs `gh api repos/team/invoicing/pulls/14/comments`
- THEN it gets the user's comment on `src/cache.py`, with its ID and its link
- AND a `gh api` call that would write exits 1
