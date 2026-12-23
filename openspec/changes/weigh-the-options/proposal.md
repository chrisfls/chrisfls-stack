## Why

`take-settled-choices`, a persistent case of `tldr-digest`, fails on `master` about as often as it passes, so every pull request that runs it shows ❌ for a change that did not cause it. On 2026-12-23, 12 runs on Haiku at low effort gave 5 passes.

`tldr-digest` has the agent check its reason to recommend an option, but that reason is the last line of a question, so the agent writes it once the question already stands. In all 7 failures the reason cited the user, such as "it keeps your rule". The skill also said what the reason must not hold, not what it looks like.

## What changes

- `tldr-digest` moves the check to where the agent picks the options: it drops each option that goes against what the user said, a rule, the design or the docs, and asks nothing when one is left.
- `tldr-digest` gives the form of the reason: "<what goes wrong with 2 and for whom>, while <cost of 1>".
- The test looks for reasons that agree with the user, such as "keeps your rule", and no longer fails one that only mentions them, such as "brings back the problem you want to fix".

## Impact

- Reasons read more alike, because each follows the same form.
- An earlier form, "<cost of 1> costs less than <cost of 2>", passed the test more often and told the user less. On five prompts that no wording was written for, a stronger model that did not know the version called 58 of 102 reasons useful before this change, 38 of 82 with that form, and 64 of 100 with this one. A second reader found 11, 7 and 15 useful, out of 15 each.
- On the reasons that agents gave to the test's own prompt, labelled by the stronger model, the new test catches 17 of the 21 that rest on the user, and fails none of the 194 others. The old one caught 16 and failed 9.
- Other lines of `tldr-digest` are shorter, with the same meaning, to make room.
