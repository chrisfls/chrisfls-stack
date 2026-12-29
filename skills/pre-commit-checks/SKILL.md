---
name: pre-commit-checks
description: Use when committing or pushing in a Git repository, to run the project's checks first.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
---

# Pre-commit checks

Catch a broken change before it leaves this machine, and before it reaches an environment that others use.

- Skip Git hooks only when the user asks.
  - Skipping: `git commit --no-verify`, `git push --no-verify`.
- Before each commit, run the project's checks that cover the staged files. Find them in the project's instructions, hooks, CI configuration and build files.
  - Linters, formatters, type checkers, compilers: `eslint`, `tsc --noEmit`, `cargo fmt --check`.
- Run only the tests that cover the change, such as the changed module's test file, never the whole suite, and run them again only after changing what they cover.
  - CI finds what the change broke elsewhere. After the push, wait for it, as [[skill:harnesses]] says, and fix what the branch broke.
  - Only where no CI runs the tests, run the whole suite once, before the last push. There, a commit that no test covers needs that run first, even for one line, and a script of your own is no test.
- Skip a check when the commit changes no file it covers.
  - Skip `eslint` when no JavaScript file and none of its configuration changed.
- Before each push to a branch that does not deploy, unless in a hurry, rerun those checks for every file the unpushed commits change, after any pull or rebase.
- Before each push, check whether the target branch deploys when pushed. Find out from the project's CI configuration and instructions.
  - Deploying branches: `staging`, `production`, any branch the project's CI deploys.
- Push to a branch that deploys only when the user asks for that deploy, because it changes an environment that others may be using.
- Before pushing to a branch that deploys, rerun those checks, build what you are about to push, and start the app to check that it runs, even in a hurry, because a broken deploy hits everyone using that environment.
- When a check fails and you cannot fix it, stop and say so at the top of your reply. Never push a failing change to a branch that deploys.
