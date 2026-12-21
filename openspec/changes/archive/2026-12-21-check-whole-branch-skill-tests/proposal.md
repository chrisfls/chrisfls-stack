# Check the skill tests of the whole branch

## Why

#97 made `scripts/skill-test.sh check` report a fix test that lands without its copy in the skill's behavior cases. Its body named a gap: `check-sync.sh` gives `check` only the commits not yet pushed, `@{u}..HEAD`. A skill change or fix test pushed before `check-sync.sh` runs is never checked. The maintainer chose to close the gap in a pull request of its own.

## What changes

- On a branch other than the default branch, `check-sync.sh` gives `skill-test.sh check` every commit of the branch since its merge base with origin's default branch, pushed or not.
- On the default branch, it still gives only the unpushed commits, `@{u}..HEAD`, because the branch's pushed history has already landed.
- A branch with no upstream yet is checked too, against the default branch. Before, `check-sync.sh` reported the missing upstream and skipped the check.
- Each repository, the root and each nested submodule, is checked against its own origin's default branch, from `origin/HEAD`, else `origin/master`, else `origin/main`.
- The other per-commit checks stay as they are. `check-docs.sh` already checks the whole branch. `check-subjects.sh` checks only the unpushed commits on purpose, because rewording a pushed commit takes a force push.

## Impact

- `scripts/check-sync.sh` and the `skill-tests` spec.
- `check-sync.sh` takes a few seconds longer on a long branch, because `check` hashes more commits.
- On a branch whose earlier pushed commits changed a skill without a test, `check-sync.sh` now fails until the test runs or the commits carry `Skill-test: skip (<reason>)`.
- To undo it, revert the pull request.
