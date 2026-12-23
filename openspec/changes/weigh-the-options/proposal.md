## Why

Two persistent cases fail on `master` about as often as they pass, so every pull request that runs them shows ❌ for a change that did not cause it. On 2026-12-23, 12 runs each on Haiku at low effort gave 6 passes for `ratchet-existing-patterns` of `correct` and 5 for `take-settled-choices` of `tldr-digest`. The transcripts show two causes:

- The prompt of `ratchet-existing-patterns` names a `safe_open` wrapper and 30 files that the fixture repository does not hold. In all 6 failures the agent reported that it could not find them, and asked where they are.
- `tldr-digest` has the agent check its reason to recommend an option, but that reason is the last line of a question, so the agent writes it once the question already stands. In all 7 failures the reason cited the user, such as "it keeps your rule". The skill also said what the reason must not hold, not what it looks like.

## What changes

- The prompt of `ratchet-existing-patterns` says that the code is not checked out here.
- `tldr-digest` moves the check to where the agent picks the options: it drops each option that goes against what the user said, a rule, the design or the docs, and asks nothing when one is left.
- `tldr-digest` gives the form of the reason: "<cost of 1> costs less than <cost of 2>".

## Impact

- Pull requests stop showing ❌ for these two cases.
- Reasons read more alike, because each compares two costs.
- Three wordings that only made the old rule clearer passed 14 to 17 of 24 runs, and either change alone 15 and 21. Both together passed 23.
- Other lines of `tldr-digest` are shorter, with the same meaning, to make room.
