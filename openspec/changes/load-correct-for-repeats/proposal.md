## Why

`ratchet-existing-patterns`, a persistent case of `correct`, passes about half the time on `master`, so every pull request that runs it shows ❌ for a change that did not cause it. The user in it says that an agent made the same mistake for the fourth time. The transcripts of 2026-12-23 show four causes:

- The skill often does not load. Its description speaks of a user who corrects a mistake, while the description of `engineering` names "the same kind of fix or change failed twice". In 8 of 24 runs the agent loaded only `engineering`, and followed `stop-digging`.
- The rule holds its three parts in one paragraph. Agents dropped the migration skill, or wrote "a migration note" instead.
- The prompt names a wrapper and 30 files in `src/` that the fixture repository does not hold, so agents reported that they could not find them.
- The judge is unreliable. Against a stronger model on 96 replies, it agreed on 68. It failed replies that hold every part.

## What changes

- The description of `correct` also names a user who says that agents keep making a mistake.
- The ratchet is a list of three parts, and says why the third is a skill and not a note.
- The prompt says that the code is in a service that is not checked out here.
- Code graders, one per part, replace the judge. They agreed with the stronger model on 90 of the 96 replies, and passed none that it failed. Of the 6 others, 5 say "note" where the rule asks for a skill.

## Impact

- More complaints about a repeated mistake reach `correct`, instead of the rules on a failing fix.
- The description grows by about 40 characters, which load in every session. The plugin costs about 960 tokens per session, under its budget of 1,000.
