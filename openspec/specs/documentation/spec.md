# documentation Specification

## Purpose

Where the repository's documentation pages live, how they are kept true to the code they describe, and how they reach the GitHub wiki.

## Requirements

### Requirement: The pages live in the repository

The repository SHALL keep each page of its GitHub wiki as `docs/<Page>.md`, named as the wiki's page is, so that a change to the code and to its documentation share one pull request.

#### Scenario: A page changes with the code it describes

- GIVEN a change to a script that a page describes
- WHEN its pull request is opened
- THEN the diff holds the script and `docs/<Page>.md`

### Requirement: Each page names what it covers

Each `docs/<Page>.md` SHALL open with the line `<!-- covers: <path> ... -->`, which lists the repository paths the page describes, files or folders separated by spaces, or nothing. `scripts/check-docs.sh` MUST fail for a page without that line, and for a covered path that does not exist.

#### Scenario: A page has no covers line

- GIVEN a page whose first line is a heading
- WHEN `check-sync.sh` runs
- THEN it fails and names the page and the line it needs

#### Scenario: A covered file is renamed

- GIVEN a page that covers `scripts/old.sh`, which a commit renamed to `scripts/new.sh`
- WHEN `check-sync.sh` runs
- THEN it fails and names the page and `scripts/old.sh`

#### Scenario: A page covers nothing

- GIVEN a page whose first line is `<!-- covers: -->`
- WHEN `check-sync.sh` runs
- THEN the page passes

### Requirement: A change to a covered path changes its page

`scripts/check-docs.sh`, which `check-sync.sh` runs, SHALL fail for each commit of the branch since its merge base with origin's default branch that changes a covered path and not the page, unless the commit carries the trailer `Docs: unchanged (<reason>)`. Its message MUST name the page, the commit, the path and the trailer. A repository with no `docs/` MUST pass.

#### Scenario: A commit changes a covered script only

- GIVEN a page that covers `scripts/session-context.sh`
- WHEN a commit of the branch changes that script and not the page
- THEN `check-sync.sh` fails and names the page, the commit, the script and the trailer `Docs: unchanged (<reason>)`

#### Scenario: The commit changes the page too

- GIVEN a commit that changes a covered path and the page
- WHEN `check-sync.sh` runs
- THEN the check passes

#### Scenario: The page does not need to change

- GIVEN a commit that changes a covered path without changing what the page says, and that carries `Docs: unchanged (a rename inside the script)`
- WHEN `check-sync.sh` runs
- THEN the check passes

#### Scenario: A trailer without a reason

- GIVEN a commit that changes a covered path and carries `Docs: unchanged`
- WHEN `check-sync.sh` runs
- THEN the check fails

#### Scenario: A change outside every covered path

- GIVEN a commit that changes only paths that no page covers
- WHEN `check-sync.sh` runs
- THEN the check passes

### Requirement: Publishing the wiki

`scripts/publish-wiki.sh` SHALL make the Markdown files of the repository's wiki the same as the `docs/*.md` of origin's default branch, removing a page that `docs/` lacks, and push the difference as one commit. With `--check` it MUST change nothing, and exit 1 with the names of the pages that differ.

#### Scenario: The wiki is published

- GIVEN a wiki that differs from `docs/` on the default branch
- WHEN `scripts/publish-wiki.sh` runs
- THEN the wiki's Markdown files equal `docs/*.md`, one commit holds the difference, and `publish-wiki.sh --check` passes

#### Scenario: A branch is in progress

- GIVEN a branch whose `docs/` differs from origin's default branch
- WHEN `scripts/publish-wiki.sh` or its `--check` form runs
- THEN it compares and publishes origin's default branch, never the branch

#### Scenario: A page was removed from docs

- GIVEN a wiki page that `docs/` no longer has
- WHEN `scripts/publish-wiki.sh` runs
- THEN the page is removed from the wiki

### Requirement: A stale wiki fails the sync check

`scripts/check-sync.sh --fetch` SHALL run `publish-wiki.sh --check` and fail while the wiki differs from the default branch's `docs/`, with a message that says to run `scripts/publish-wiki.sh`. It SHALL pass when origin's default branch has no `docs/`, and warn, not fail, when the wiki cannot be reached.

#### Scenario: A page change has merged

- GIVEN a merged pull request that changed `docs/Home.md`
- WHEN `check-sync.sh --fetch` runs before the wiki is published
- THEN it fails, names `Home.md`, and says to run `scripts/publish-wiki.sh`

#### Scenario: The wiki cannot be reached

- GIVEN a machine with no network
- WHEN `check-sync.sh --fetch` runs
- THEN it warns that the wiki was not checked, and does not fail for it

### Requirement: Only a plugin's docs are checked

`scripts/check-sync.sh` SHALL run `check-docs.sh` and `publish-wiki.sh --check` only on a repository that holds `.claude-plugin/plugin.json`, because another repository's `docs/` and wiki follow rules of their own.

#### Scenario: An app with its own docs and wiki

- GIVEN an app with no `.claude-plugin/plugin.json`, a page in `docs/` with no covers line, and a wiki written by hand
- WHEN `check-sync.sh --fetch` runs on it
- THEN it reports nothing about `docs/` or the wiki

#### Scenario: A plugin whose wiki is out of date

- GIVEN a plugin whose wiki differs from the `docs/` of its default branch
- WHEN `check-sync.sh --fetch` runs on it
- THEN it fails and names each page that differs
