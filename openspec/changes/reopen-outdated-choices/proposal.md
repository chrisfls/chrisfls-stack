# Reopen a choice once its reason is gone

## Why

An agent told the user that a page had to run on their laptop, because it could wake only the agents of its own machine. The user put it there, and not on a server that is always on. The agent then built the bridge that wakes agents on any machine, and reported it in several replies, but never said that the laptop's reason was gone. The user found out a day later, by asking why.

`straight-answers` told agents to correct a claim once a check refutes it. The agent's own work had refuted this one, and no check looked at it again.

## What changes

- `straight-answers` has the agent hold its result against each reason behind an earlier choice before it reports its work. The reply opens with any reason the work disproves, the choice it led to, and what the agent would choose now.
- It loses its line on what to check before a question, which `continue-if-safe` already says.

## Impact

- One skill, and one requirement of `claims`.
