## Why

`scripts/skill-test.sh comment` kept a persistent case's rows as long as its skill still had `evals/<skill>.md` at the head. A branch that ran a case and then removed its section still showed that case, and a failing removed case turned the headline to ❌. Once the last comment named the head, nothing could repost a corrected comment either.

## What Changes

- `comment` shows a persistent case only when the head's `evals/<skill>.md` still has it, as `split_test` reads that file.
- `comment --from-base` ignores earlier skill-test comments and shows every case the branch adds since the merge base, to repost a comment after a fix like this one.

## Impact

- `scripts/skill-test.sh`, the skill-tests spec, and the `skill-tests` repository skill.
- A pull request that removes no case gets the same comment as before.
