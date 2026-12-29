---
name: propose-changes
description: Use when proposing a change to this repository, changing a page of its wiki, or opening or pushing to a pull request here.
---

# Propose changes

- Commit straight to `master` when the maintainer asked for the change, or already agreed to it. Open a pull request when a choice in it waits on them, or when they ask for one.
- Write no spec, proposal or task list for a change: the commit message or the pull request's body says what changed and why.
- Publish the wiki, as "The wiki" says, when a merged pull request changed `docs/`.

## The wiki

`docs/<Page>.md` is the source of each page of the repository's GitHub wiki. Never edit the wiki itself: `scripts/publish-wiki.sh` makes it the same as `docs/` on `master`.

- Each page opens with `<!-- covers: <path> ... -->`, the repository paths it describes, or `<!-- covers: -->` for none. A commit that changes a covered path changes the page too, or carries the trailer `Docs: unchanged (<reason>)`. `check-sync.sh` fails without either.
- Link between pages as the wiki does, `[text](Page-name#anchor)`, without `.md`.
- After a pull request that changed `docs/` merges, run `scripts/publish-wiki.sh` from `master`. `check-sync.sh --fetch` fails until the wiki matches.

## The pull request

Before opening a pull request, pushing to one, writing its body, changing its draft state or posting its test results, read `references/pull-requests.md`.
