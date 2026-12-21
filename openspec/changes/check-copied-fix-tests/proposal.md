# Check that a fix's test is copied into its behavior cases

## Why

Since #66, the pull request or commit that lands a fix copies its change test into the skill's persistent file, so that each new model replays the failure it fixed. #66 left the check out, and said to add it if the next fixes skipped the copy. #92 did: it landed the fix test `evals/brainstorm/20261220T1838Z.md` with no `evals/brainstorm.md` to copy it into. Nothing failed, so no one noticed until the pull request had merged.

## What changes

- `scripts/skill-test.sh check` reports each fix test that its range adds without a copy in `evals/<skill>.md` in the same range. A copy is a case with the same prompt, whitespace aside: a `## behavior:` case, a `## trigger` case for a test that checks only that the skill loads, or a `## skip` case for a test with `expect: skip`. `check-sync.sh` runs `check`, so a branch that skips the copy fails it.
- A new `evals/brainstorm.md` holds #92's fix test as `## behavior: three-or-more-approaches`.

## Impact

- `scripts/skill-test.sh`, the `skill-tests` spec and a new `evals/brainstorm.md`.
- A full run of the persistent cases costs 3 more runs, for the brainstorm case.
- Fix tests that landed before this change are left as they are. The tests of `stay-in-your-lane` and `stop-digging` stay uncopied, because cases already in their files cover them, as #89 found. The tests of `check-dont-ask` and `stack-principles` landed passing, but failed 0 of 3 runs as persistent cases on Haiku and on Sonnet, so #89 left them out until the skill or the test is fixed.
- The `skill-tests` repository skill already says to copy, so it stays as it is, and needs no change test.
- To undo it, revert the pull request.
