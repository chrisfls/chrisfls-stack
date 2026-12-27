# Find the failure

A request to change a skill, even one worded as a feature, usually comes from something that just went wrong. Find that case before you choose the change:

- Search the user's past sessions, newest first, for the request that went wrong, with `scripts/find-case.sh --all <word>...`, or as "Find earlier sessions on a ticket or branch" in `skills/harnesses` says. Read what the agent did, and which line of the skill led to it.
- Replay the user's own words from that session as the change test, and check that it fails without your change.
- Ask the user for an example, or advise against the change, only when the search finds no case.
