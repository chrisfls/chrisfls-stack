# Send the agent back when it stops on a step it could take

## Why

Agents end turns with a question they could act on, such as "Want me to make that edit?", though `check-dont-ask` tells them not to. The maintainer suggested that a stop hook with Haiku at low or medium effort could solve many of the problems at the end of a turn.

A sample of 617 real turns, two weeks of the maintainer's own sessions, shows how far that holds. A stronger model labelled each one by what the user typed next:

| How the turn ended | Turns | Can Haiku catch it? |
| --- | --- | --- |
| Well | 398 | |
| The user corrected a wrong claim or a wrong step | 84 | No. In 54 of them, the message shows no sign of it. |
| The user asked what the message meant or what was pending | 64 | No. On half of the turns, Haiku at low effort flagged 13 of 48 of these, and 81 of 250 good ones. |
| The agent asked for a go-ahead it did not need | 56 | Yes, in part |
| The agent left something undone | 15 | Yes, in part |

## What changes

- A new script, `scripts/keep-going.sh`, runs as a Stop hook. Haiku quotes the step that waits for the user, if any, and sorts it. When the agent could take it alone and undo it later, and the work stands still without it, the hook sends the agent back once.
- It is off until the user sets `CHRISFLS_STACK_KEEP_GOING` to an effort, `low` or `medium`.
- It checks only this one problem, because Haiku could not tell an unclear message from a clear one.

## Impact

- Replaying the 617 turns with Haiku at low effort: it sends 136 back, and Opus then takes 93 of the steps. The user had wanted 40 of those, said nothing about 42, and went against 11. Opus judged from the texts alone, so these figures are an estimate.
- Medium effort is no better: it sends back 142 turns, 69 of them for a step the user wanted, against 63 of 136 at low.
- Eight live sessions on the made-up app with the hook on, given "the upload test fails now and then": in all 6 that it sent back, the agent fixed the test. Without the hook, 1 of 4 did. One of the 6 pushed the fix to an unrelated branch, along with an unpushed commit of the user, so the note now rules that out, and the 3 sent back after that left the branch alone.
- It adds about 3 seconds and one Haiku call to each turn, and nothing to a session's context.
- Claude Code only for now. Codex runs the same hook, but no run has confirmed it there.
- To undo it, unset the variable, or revert the commits.
