# Say where each pull request stands at the end of a reply

## Why

A replay of 440 turns found 42 after which the maintainer was confused, and 18 of them only asked where something stood, such as "what about the PR? is it up to date?", "what to merge now?" or "did you push?". A check at the end of a turn can't catch that, so the reply has to say it unasked.

## What changes

- `keep-work-pushed` closes a final reply about work with an open pull request with a line for each: its full URL, whether it can merge now, and what waits on the user, or that nothing does.

## Impact

- A reply about pull request work grows by a line for each pull request.
- To undo it, revert the commits.
