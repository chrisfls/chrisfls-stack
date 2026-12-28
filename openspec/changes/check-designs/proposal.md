## Why

Agents present designs that a search, or a second read of the request, would have changed.

- The maintainer asked for a design for how agents ask questions. Five agents working in parallel, and the agent that led them, each designed a program from nothing. A widely used open source tool already did most of the job, and none of them had searched for one.
- The design leaned on a plugin in one agent program. The request said that it "must be independent of the AI provider and agent harness", and the agent had read that line. The next draft still missed 9 of the 52 things the request asked for, and called results tried that had been tried only where the maintainer does not work.

`brainstorm` was the only skill on designing. It asks for neither check, and only the user can start it, which that request did not do.

## What changes

- A new hidden skill, `measure-twice`, holds both checks: what already exists, and the user's own words. `engineering` lists it, so an agent finds it when it is asked for a design.
- `brainstorm` names it where it proposes approaches and where it describes the design.
- `scripts/skill-test.sh` lets a test reach the web when its `tools` list WebSearch or WebFetch, so that a test can see whether the agent searched. Other tests stay offline.

## Impact

- A request for a design costs one more file to read, a few web searches and a list of requirements. A small change that follows a pattern of the project skips both checks.
- `brainstorm` stays a command. Its questions one at a time and its approval of the whole design would get in the way of a request that only asks for a design.
- No repository skill covers designing. A line in `propose-changes` that asked the same of a `design.md` changed nothing, 6 of 6 runs with it and without it, so it is not part of this change.
- The description of `engineering` grows by one trigger.
- The result of a test that reaches the web can change with what the web holds.
