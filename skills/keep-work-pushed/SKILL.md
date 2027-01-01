---
name: keep-work-pushed
description: Use when you change files in a Git repository.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: setup-stack
---

# Keep work pushed

## Essentials

- Commit each step as soon as it works, without asking, and push right after each commit. Treat every unpushed change as already lost.
- Never credit an AI in a commit or pull request, even when older ones do, unless the user or the harness asks.
- After a push to a branch with an open pull request, reread its title and body, and correct in the same turn what the push made untrue, such as with `gh pr edit`.
- End each reply about an open pull request with a line of its full URL, whether it can merge now, and what the user does next.

## Rules

- Before your first commit, read [[skill:pre-commit-checks]], even if you already ran the tests. Run the checks it says before each commit and push.
- Write each commit message as [[skill:know-your-audience]] says.
- End every turn with all changes committed and pushed, even when the work waits on the user's answer to a question. Say in your reply what waits on that answer.
- Reread a pull request after a subagent's push too, with `gh pr view --json title,body,author`, and correct it as [[skill:know-your-audience]] says. Only when its author is not the login that `gh api user --jq .login` prints, tell the user what is untrue instead.
- Commit and push before any risky operation.
  - Risky operations: a rebase, a reset, a large refactor.
- Commit on the current branch. On the default branch, or a branch that deploys when pushed, create a branch from the default branch first, unless the project's instructions say to work there.
- With submodules, commit and push inside each submodule first, then record its new commit in the parent.
- Force-push only when the user asks.
- Before deleting anything, follow `chrisfls-stack:safe-delete`.
- Never commit secrets.
- When a push fails, say so at the top of your reply, with the error.

## Before your final reply

1. Run `<this skill's folder>/../../scripts/check-sync.sh --fetch <repository root>`. Fix what your own changes caused, and name the rest in your reply, such as files that another session changed.
2. For each open pull request of the work, also one you only pushed to, run `gh pr view <number> --json url,mergeStateStatus,statusCheckRollup`, after your last push.
3. End the reply with one line for each of them, even when you wrote about it above: its full URL, whether it can merge now, and what the user has to do next, or that nothing waits on them. Such as `https://github.com/org/repo/pull/7: conflicts with main, so it can't merge yet. Nothing for you to do: I fix that next.`
