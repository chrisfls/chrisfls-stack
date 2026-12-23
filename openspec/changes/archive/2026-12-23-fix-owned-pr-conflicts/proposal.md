# Fix the conflicts of the user's own pull request

## Why

`straight-answers` has an agent look at a pull request's merge state and say when it conflicts, and stop there. The user then has to ask for the fix, even on their own pull request. The maintainer said that it is often good to fix those conflicts without asking.

## What changes

- `straight-answers` gets a line after the one on describing a pull request: the agent fixes the conflicts of the user's own pull request and pushes, even if the user only asked about the pull request. It asks only if the user must choose between the two sides.
- The line on describing a pull request reads its author too, and the new one says how to find the user's login. In test runs without that, agents took the author for someone else and left the conflicts.

## Impact

- `skills/straight-answers/SKILL.md`, one line longer.
- The fixture repository gets the branch of its made-up pull request #15, which conflicts with `main`, so that a test can see whether the agent fixes it. Its made-up `gh` answers `gh api user`.
- `git fetch` and `git push` now work in tests on a Mac whose first Git is the Xcode shim. They failed in the sandbox.
