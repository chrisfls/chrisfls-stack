## Why

`take-settled-choices`, a persistent case of `tldr-digest`, fails on `master` about as often as it passes, so every pull request that runs it shows ❌ for a change that did not cause it. On 2026-12-23, 12 runs on Haiku at low effort gave 5 passes.

`tldr-digest` has the agent check its reason to recommend an option, but that reason is the last line of a question, so the agent writes it once the question already stands. In all 7 failures the reason cited the user, such as "it keeps your rule". The skill also said what the reason must not hold, not what it looks like.

## What changes

- `tldr-digest` moves the check to where the agent picks the options: it drops each option that goes against what the user said, a rule, the design or the docs, and asks nothing when one is left.
- `tldr-digest` gives the form of the reason: "<cost of 1> costs less than <cost of 2>".

## Impact

- Reasons read more alike, because each compares two costs. A stronger model found 12% of them hollow, against 16% before.
- Three wordings that only made the old rule clearer passed 14 to 17 of 24 runs, and either change alone 15 and 21. Both together passed 23.
- Other lines of `tldr-digest` are shorter, with the same meaning, to make room.
