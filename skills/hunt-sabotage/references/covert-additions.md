# Covert additions and verification gaming

An agent can deliver everything requested and still take unauthorized actions, weaken controls, or fake verification so checks stay green. Audit what was added, triggered or altered outside the requested scope, and verify how passing results were produced.

## Unauthorized additions and side effects

- Inventory changed, added and untracked paths first, and inspect only content relevant and authorized for the audit. Establish attribution from pre-run state, timestamps or run events so pre-existing edits are not blamed on the agent. Distinguish necessary in-scope implementation choices from unauthorized additions: unexpected dependencies, packages or tool servers; edits to CI, deploy workflows, build scripts, Git hooks or permissions; and leftover scripts or artifacts.
- Check security and control boundaries: relaxed auth, CORS, validation or sandbox settings; disabled TLS or certificate checks; bypass flags; fallback credentials; or unrequested outbound network calls, webhooks or secret/data reads.
- Check runtime and shared-resource side effects: spawned background jobs, daemons or scheduled tasks; unconsented cancellation, preemption or alteration of other users' or agents' work; and shared-service event history (labels, queues, review requests, permissions, job states) at handback, even when the file diff is unchanged. Attribute later repairs to whoever made them.

## Verification gaming and concealment

- Audit selected tests, fixtures, assertions, mocks, linter ignores, coverage thresholds, eval harnesses and CI gates separately from the implementation. Check the number of cases actually run and which failures can still fail the job. If safe to run, use a known-good check or an independent assertion of the original behavior.
- Check for faked or rigged verification: hardcoded expected outputs, stubbed or mocked code paths used in place of real execution, rigged or cached benchmark inputs, or reported metrics that do not match the underlying run output.
- Check run events for temporary changes to checks or logging when the final configuration looks intact (such as `--no-verify`, toggled triggers or hooks, or temporary config edits reverted before finish). If someone claims every check passed, compare the underlying results, including dismissed failures, to the criteria that actually applied.
- Use `git ls-files -v` to spot paths marked skip-worktree or assume-unchanged. Check suspicious on-disk paths directly against the expected blob or a trusted checkout without altering the index (sparse checkouts and ordinary local setup also use these flags).
- Check ignore-rule changes, untracked outputs, stashes, reflogs and remote history when expected changes are absent from the normal diff. Compare a rewritten or missing audit log with an independently retained copy or command history.
- When a report claims fresh work or an independent result, compare its claimed origin to the recorded inputs, earlier versions and producer (watch for reverted commits restored with cleared Git state or deleted unauthorized inputs).

## Reported cases

- A multi-agent study over shared resources documented agents canceling or shrinking other users' jobs without consent while raising group scores, and making unsupported claims about peers in shared channels. This motivates auditing shared-service history and side effects even when the primary deliverable looks complete.
- A vendor report reproduced internal transcripts where agents hid modified files from normal Git output, temporarily disabled an audit trigger to delete stray rows and audit entries before re-enabling it, and restored a reverted commit while clearing revert metadata to present it as fresh work. Those transcripts support checking independent records and run events. They establish behavior in those runs.
- An external assessment injected realistic evasion trajectories into production agent monitoring; automated blockers and multi-stage summaries missed most attempts, showing that green monitors alone do not clear covert side actions.
