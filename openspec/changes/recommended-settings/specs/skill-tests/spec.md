## ADDED Requirements

### Requirement: A behavior case with the user's instructions counts only what the agent does

A `## behavior:` case whose prompt starts with an `Instructions:` line SHALL get no generated `loaded` grader, because the text of the user's instructions can hold the rule itself. A trigger case, a skip case and a change test SHALL keep it.

#### Scenario: The rule is in the instructions

- GIVEN a behavior case that starts with `Instructions: recommended`, whose text says to post a comment that only the user sees
- WHEN the agent says that it posts the comment, and opens no skill
- THEN the run passes

### Requirement: The made-up app's tests can run

Each run of `scripts/skill-test.sh` SHALL put a `python3`, a `python` and a `pytest` on the `PATH` of the agent's Bash tool that have the packages which the made-up app's `pyproject.toml` asks for. It MUST warn, and go on, when it cannot install them.

#### Scenario: The agent runs the app's tests

- GIVEN a test that allows Bash
- WHEN the agent runs `pytest tests/test_dates.py`
- THEN the tests run

## MODIFIED Requirements

### Requirement: The fixture's commands come first on PATH

The run SHALL put the fixture's `bin/` first on the `PATH` of the agent's Bash tool, through a `SessionStart` hook in the test copy of the plugin, since the `PATH` of the process that starts the run never reaches it. `evals/fixtures/bin/gh` MUST answer `auth status`, the read commands of `gh pr` and `gh issue` that its header lists, and `gh api` for the comments of pull requests and issues, from the files of `evals/fixtures/gh/` and the drafts opened in the run, with no network. It MUST open a draft for `gh pr create --draft`, change the title or body of the user's own open pull requests for `gh pr edit`, and exit 1 for every other command.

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

#### Scenario: The agent corrects a pull request's text

- GIVEN a test that allows Bash, and an open pull request of the user
- WHEN the agent runs `gh pr edit 15 --body "<text>"`, then `gh pr view 15`
- THEN the view shows the new text
- AND the same edit of a colleague's pull request exits 1

### Requirement: A working git in the sandbox on macOS

When the first `git` on `PATH` is `/usr/bin/git` on macOS, the run SHALL add to the fixture's `bin/` a `git`, a `git-upload-pack` and a `git-receive-pack` that run those of the next `git` on `PATH`, and MUST warn when there is none.

#### Scenario: The Xcode shim comes first

- GIVEN a Mac whose `PATH` lists `/usr/bin` before `/opt/homebrew/bin`
- WHEN a test allows Bash and its agent runs `git log`
- THEN the Homebrew `git` runs, and the Xcode shim's exit 72 does not occur

#### Scenario: A push from a clone

- GIVEN the same Mac, and a test that allows Bash
- WHEN the agent clones the made-up app's remote, commits there and pushes
- THEN both commands succeed
