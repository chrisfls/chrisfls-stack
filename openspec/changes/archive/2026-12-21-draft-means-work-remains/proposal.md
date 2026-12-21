## Why

The maintainer reads a draft pull request as unfinished work, and reviews only pull requests marked ready. Two rules left finished work in draft:

- `ask-before-notifying` opened every pull request as a draft and marked it ready only when the user asked, even in a repository where marking it ready notifies no one but the user.
- The `propose-changes` repository skill kept a pull request a draft while a decision waited on the maintainer, so the decision waited on a review that the draft held back.

A draft is worth keeping only while it spares someone else a notification: a code owner, a reviewer, a commenter or a watcher.

## What changes

- `ask-before-notifying`: a pull request still opens as a draft. Once only the user's review or decisions remain, even right after opening it, the agent marks it ready without asking, if the user owns the repository and the pull request has no other code owner, reviewer or commenter. Marking any other pull request ready still waits for the user to ask. The agent cannot see a repository's watchers, so it judges from what it can see.
- The skill tests' `gh` stub ignores `--repo` and takes a pull request's URL, as `gh` does.
- `propose-changes`: a pull request is marked ready once its tests have run, even with decisions pending, and goes back to draft only for a test rerun or a page update.
- The skill tests' `gh` stub also answers `pr checks`, and opens a draft for `gh pr create --draft`, kept for the rest of the run, so that a test can watch the agent open a draft and carry on with it. The fixture gets a finished, pushed branch, `csv-total-row`, to open it from. Because the tests of `ask-before-notifying` now allow Bash, the stub also knows the open pull request #14 with the review comment that the `answer-in-thread` case names, in `evals/fixtures/gh/open-prs.json`, so that the agent finds the pull request the prompt talks about.

## Impact

- Pull requests in repositories the user owns reach the user's review queue without a prompt.
- Pull requests in shared repositories behave as before.
- The change-proposals requirement "Draft until decided and tested" becomes "Draft until tested".
