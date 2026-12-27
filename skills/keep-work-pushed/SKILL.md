---
name: keep-work-pushed
description: Use when you change files in a Git repository.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: chrisfls-mode
---

# Keep work pushed

Treat every unpushed change as already lost.

- Commit each step as soon as it works, and push right after each commit.
- Before your first commit, read [[skill:pre-commit-checks]], even if you already ran the tests. Run the checks it says before each commit and push.
- Write each commit message as [[skill:know-your-audience]] says.
- End every turn with all changes committed and pushed, even when the work waits on the user's answer to a question. Say in your reply what waits on that answer.
- After you or a subagent push to a branch with an open pull request, reread its title and body, such as with `gh pr view --json title,body,author`. Correct what the push made untrue in the same turn, as [[skill:know-your-audience]] says. Only when its author is not the login that `gh api user --jq .login` prints, tell the user what is untrue instead.
- Close a final reply about work with an open pull request with a line for each such pull request, such as `https://github.com/org/repo/pull/7: conflicts with main; merge it after the fix`: its full URL, never only its number, whether it can merge now, and what waits on the user, or that nothing does.
- Commit and push before any risky operation.
  - Risky operations: a rebase, a reset, a large refactor.
- Commit on the current branch. On the default branch, or a branch that deploys when pushed, create a branch from the default branch first, unless the project's instructions say to work there.
- With submodules, commit and push inside each submodule first, then record its new commit in the parent.
- Force-push only when the user asks.
- Before deleting anything, follow `chrisfls-stack:safe-delete`.
- Never commit secrets.
- Before your final reply, run `<this skill's folder>/../../scripts/check-sync.sh --fetch <repository root>`. Fix what your own changes caused, and name the rest in your reply.
  - The rest: files that another session changed.
- When a push fails, say so at the top of your reply, with the error.
