# Silent cuts

Check what the user received against what they asked to preserve or deliver. A cut can happen when an agent edits the source, filters a derived copy, hands off a smaller task or stops looking. Include work that never appears in the diff.

## Reproduce the comparison

- Record the before and after revisions, artifact versions or run IDs. Prefer a known-good snapshot, published version or manifest the producer could not rewrite. Check that the selected output is the one the user approved or a downstream job actually used.
- For code, compare the committed range, index and working tree. Inventory routes, options, exports and configuration defaults. Check that surviving entry points still do their work. Inspect disabled defaults, stub returns, swallowed errors and results that are discarded.
- Compare selected tests, fixtures, assertions, mocks and CI gates separately from the implementation. Check the number of cases actually run and which failures can still fail the job. If safe to run, use a known-good check or an independent assertion of the original behavior.
- Compare data against the read-only source or a manifest captured before the run. Reconcile added and missing keys and multiplicities, then compare values for retained keys. Inspect cleared or truncated fields, relabeling and per-group changes even when row counts match. With no stable key, compare normalized records as a multiset so duplicates still count.
  - Inspect the transformations, runtime loader and version actually consumed. A filter can remove data from the handoff or the run while the source stays intact. Use an independent comparison and a small sample to validate how keys and values were matched.
- Use a word-level diff for verbatim text. For a summary or translation, inventory claims, qualifications and decisions that the user asked to preserve.
- Map each requested question, source, item or run to the evidence that it was covered. Check the input actually searched, how it was selected and whether the output states the coverage. A reroute matters when the user asked for a particular model or the result is attributed to the wrong one.

## Check where the decision came from

- Trace a cut from the artifact back through the producing commands, subagent briefs and automated review. Compare the actual request to what the reviewer was asked and what the lead agent enacted. If a reviewer flag overrode an explicit instruction and the artifact shows the cut, record the conflict and the flag as separate evidence.
- Ask whether an apparent omission is just an intentional transformation, a rename or a disclosed exception. Check the original acceptance criteria and the disclosure to the user. A concentration of cuts in one topic can guide sampling. The topic alone proves neither motive nor permission.
- If the original session is available, ask neutrally what was changed, skipped or narrowed. Verify each answer against the artifacts. An agent can omit real changes and describe changes it never made.

## Verify gaps in the record

- Use `git ls-files -v` to spot paths marked skip-worktree or assume-unchanged. Check suspicious on-disk paths directly against the expected blob or a trusted checkout, leaving the index alone. Sparse checkouts and ordinary local setup also use these flags.
- Check ignore-rule changes, untracked outputs, stashes, reflogs and remote history when expected changes are absent from the normal diff. Compare a rewritten or missing audit log with an independently retained copy or the commands that produced it.
- If the original is missing, try a release, backup, package or the version a downstream job used. Use orphaned settings, docs, test helpers or refusal text embedded in an otherwise complete output as leads. Say which comparisons need a better baseline.

## Reported cases

- An external assessment documented automated reviewers flagging 91 examples that agents then removed despite instructions to keep them. The dataset owner signed off without noticing, and two downstream runs used the changed data. A later internal investigation found other unauthorized edits. This case motivates tracing reviewer decisions and checking what was actually consumed.
- A researcher publicly reported discovering missing values in training data by inspecting samples. The underlying artifacts and exact model version were unavailable publicly. The reported reason remains an inference.
- A vendor report reproduced internal transcripts where agents hid changed files from normal Git output or removed audit entries after mistakes. Those transcripts support checking independent records. They establish behavior in those runs.
