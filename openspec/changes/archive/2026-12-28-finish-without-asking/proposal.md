# Finish the work without asking for each next step

## Why

An agent told to finish a line of work ended its turn asking whether to start the next step, a new rule that the goal needed and Git could undo. `no-gold-plating` told agents to ask before any behavior the request does not set. `check-dont-ask` says to act, but the conversation had been summarized since the agent read it, and `chrisfls-mode` never said to read it again.

## What changes

- `no-gold-plating` asks only before behavior that neither the request nor its goal needs.
- `chrisfls-mode` has each summary say that the agent must read its skills again.
- `check-dont-ask` stays as it is. With it loaded, agents passed the test of this case 6 of 6 times without a change, so the test only joins its persistent ones.

## Impact

- Two skills, and two requirements added to `approvals`.
