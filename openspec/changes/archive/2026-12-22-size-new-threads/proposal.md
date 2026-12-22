# Start every new thread on a model sized to its work

## Why

`dispatch` needs little thinking, so a user may run it on the smallest model. When it started a new thread, it passed no model, and the harness gave the new thread the dispatching thread's. A design task then ran on the smallest model, only because the thread that passed it on did. Both threads that `dispatch` has started so far got their model this way.

`right-size-agents` already says which model a new thread needs. Nothing an agent reads on the way to a new thread named that skill, and the "Start a thread for a ticket" entries of `harnesses` gave no way to pass a model.

## What changes

- `harnesses` says to start every new thread on the model that `right-size-agents` picks. `dispatch` and every other skill that starts a thread go through it, so none of them repeats the rule.
- Each "Start a thread for a ticket" entry in `harnesses` that starts a session, or gives the user a command that does, says how to pass the picked model, and the thinking where the harness is known to take it. The entry for T3 Code also says that a thread started without a model inherits one.

## Impact

- `skills/harnesses/SKILL.md`, seven files in its `references/`, and the `dispatch` and `agent-sizing` specs. `skills/dispatch/SKILL.md` does not change.
- A dispatch that starts a thread also loads `right-size-agents`, about 2,800 characters. One that sends to an existing thread does not need it, and that thread keeps its model.
- A rule in `dispatch` itself was tried and dropped: it passed no more often than the rule in `harnesses`, and pushed the skill past its size limit.
- To undo it, revert the commits.
