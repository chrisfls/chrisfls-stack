# Give the true reason why a skill test case failed

## Why

Issue #142 asks that a failing row of the skill-test comment says why in prose, with the root cause first. The first version, in #144, left three gaps:

- A check that something is absent got the opposite reason. A skip case whose skill loaded said "the skill was not loaded", and a reply that held a forbidden phrase "did not match" it. The results kept from earlier runs hold 26 such failures.
- When the judge voted no, the row did not say that the cause is still unknown. The result file keeps the judge's votes and no reason.
- Pattern checks printed only a raw regex, with its pipes escaped, and no number of runs.

## What changes

- `why` says what each failing check saw, in a phrase with the number of runs: the skill was loaded but should not be, the last message has text that it must not have, the agent did not read a file.
- When the judge voted no in a run whose skill loaded, and gave no reason, `why` ends by saying that the root cause needs a read of the trace, and how to keep one.
- The comment prints a regex as code.

## Impact

- Changes two requirements of `skill-tests` and adds one. See the delta.
- Result lines written before this change keep the `why` they have. The comment shows only lines that its own branch adds, so no new comment repeats them.
