---
name: propose-changes
description: Use when making, committing or landing a change to this repository, changing a page of its wiki, or opening or pushing to a pull request here.
---

# Propose changes

- Land each change through a pull request, also one that the maintainer asked for or agreed to, because that is where they review it. The maintainer merges it, unless they ask you to.
- Work on a branch from `origin/master`, in a worktree of your own, because other sessions share the checkout.
- Commit straight to `master` only what leaves nothing to review, such as the pointer to a submodule's merged commit, or the test results of what is already on `master`.
- Write no spec, proposal or task list for a change: the commit message or the pull request's body says what changed and why.
- Publish the wiki, as "The wiki" says, when a merged pull request changed `docs/`.

## The wiki

`docs/<Page>.md` is the source of each page of the repository's GitHub wiki. Never edit the wiki itself: `scripts/publish-wiki.sh` makes it the same as `docs/` on `master`.

- Each page opens with `<!-- covers: <path> ... -->`, the repository paths it describes, or `<!-- covers: -->` for none. A commit that changes a covered path changes the page too, or carries the trailer `Docs: unchanged (<reason>)`. `check-sync.sh` fails without either.
- Link between pages as the wiki does, `[text](Page-name#anchor)`, without `.md`.
- After a pull request that changed `docs/` merges, run `scripts/publish-wiki.sh` from `master`. `check-sync.sh --fetch` fails until the wiki matches.

## The pull request

Before opening a pull request, pushing to one, writing its body, changing its draft state or posting its test results, read `references/pull-requests.md`.
