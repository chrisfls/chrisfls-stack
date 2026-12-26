## 1. Reasons

- [x] 1.1 Record `why` on each result line from the failing graders of the runs, in `scripts/skill-test.sh`.
- [x] 1.2 Render a line of prose under the table for each ❌, ⚠️ or ➖ row that has a `why`.
- [x] 1.3 Render the comment in a sandbox with a stubbed `gh`, and check that the row and its line show.
- [x] 1.4 Run `claude plugin validate .`.
- [x] 1.5 Validate the change with OpenSpec's `--strict` check.
- [x] 1.6 Run one live case on Haiku, `trust-but-verify` behavior cases at low effort, $0.090, and check that its result lines carry `why`.
- [x] 1.7 Put the root cause first in `why`: a run whose `loaded` grader failed says the skill was not loaded.
