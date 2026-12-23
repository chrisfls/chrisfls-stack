## Why

`ratchet-existing-patterns`, a persistent case of `correct`, often fails on `master`, so a pull request that runs it shows ❌ for a change that did not cause it. In the case, the user says that an agent made the same mistake for the fourth time. The transcripts of 2026-12-23 show three causes:

- The rule holds its three parts in one paragraph. Agents dropped the migration skill, or wrote "a migration note" instead.
- The prompt names a wrapper and 30 files in `src/` that the fixture repository does not hold, so agents reported that they could not find them.
- The judge is unreliable. Against a stronger model on 96 replies, it agreed on 68. It failed replies that hold every part.

## What changes

- The ratchet is a list of three parts, and says why the third is a skill and not a note.
- The prompt says that the code is in a service that is not checked out here.
- Code graders, one per part, replace the judge. They agreed with the stronger model on 90 of the 96 replies, and passed none that it failed. Of the 6 others, 5 say "note" where the rule asks for a skill.

## Impact

- `skills/correct/SKILL.md`, its persistent case and a change test.
- The description stays as it is. A longer one, which also named a user who says that agents keep making a mistake, passed this case in 32 of 36 runs, against 29 of 36, which chance explains. It would add tokens to every session.
