## Why

A pull request shows ❌ for tests that its change did not break, so its author spends hours on them and its reader learns to ignore ❌.

- 3 runs cannot tell a broken case from an unlucky one. A case that passes 8 of 10 runs falls under 2 of 3 in one of ten tries, and a full run has more than 100 cases. From the pass rates in `evals.jsonl`, a full run where nothing broke shows 7 to 8 ❌.
- The Haiku judge fails right answers. On 168 replies, a stronger model passed 13 that Haiku failed, and failed 5 that Haiku passed. An agent read 9 of the 13, and Haiku was wrong on each, such as on 3 plans whose first step was the search that the question asks about.
- Some graders match one wording. Three regexes failed replies that say the right thing in other words, and `loaded` missed a skill whose reference another skill sent the agent to.

## What changes

- A persistent case under 2 of 3 runs gets 9 more runs, and 12 in the plugin as it is at the merge base. It then passes at 8 of 12, and fails only when it does worse than the base by more than chance.
- The judge is Sonnet.
- `loaded` also counts a read of the skill's `references/` in a behavior case.
- Three regexes, in the tests of `propose-changes`, `restack` and `writing-scripts`, accept the other wordings.

## Impact

- In a simulation on the same pass rates, a full run where nothing broke shows one ❌ in two runs, down from 7 in each.
- It misses little more: it still catches 88% of the cases that drop to 2 passes in 10, against 89% now, and 59% of those that drop to 4 in 10, against 63%.
- A full run costs about $2.70 instead of $2, plus $0.60 for the judge.
- `--runs` works as before, with no second round.
