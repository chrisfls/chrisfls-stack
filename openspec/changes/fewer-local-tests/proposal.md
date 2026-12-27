# Run only the tests that cover the change, and leave the rest to CI

## Why

The maintainer wants an agent to run, on this machine, the fewest tests that prove its change works. Running the whole suite before each push holds up the work, and CI runs it anyway. `autonomous-mode` told agents to run every check of CI locally before each push.

## What changes

- `pre-commit-checks`: run only the tests that cover the change, wait for CI after the push, and fix what the branch broke. Where no CI runs the tests, run the whole suite once, before the last push.
- `autonomous-mode`: follow `pre-commit-checks` before each push, in place of every check that CI runs.

## Impact

- A break elsewhere shows after the push, on the agent's own branch, not before it.
- A push to a branch that deploys keeps its own checks.
