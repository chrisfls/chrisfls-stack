## Why

The maintainer twice had several agents do the same task without seeing each other, judged the results, and built one from the best parts. Each time the way to run it had to be worked out again: the brief, the checks, how to combine. The maintainer asked for a skill that does it, with three agents by default and a number the user can raise, in the way of pstack's `arena`.

What the two rounds showed:

- Harder material in the second round brought out problems that the easy sample had hidden.
- Checks tied to one result's own structure broke when a part came in from another result.
- The lead ran out of context while combining, so decisions belong in a file.
- It does not pay for a task with one right answer or a small change.

## What changes

- A new command, `arena`, runs the round: one brief, the same checks for every result, judging, and combining on top of the best whole result.
- `right-size-agents`, which agents load before they start a subagent, names it for several agents on the same task, so a request in plain words finds it too. It joins no index, so it adds nothing to the context of a session that does not use it.

## Differences from pstack's arena

- The user sets the number of agents, where pstack takes it from a list of models in Cursor's settings.
- The agents know how they are judged, where pstack keeps that for the judge. The maintainer's agents did, in both rounds.
- There is no second judge from another vendor, because not every user has one. `orchestrate` says how to brief a reviewer.
- It adds the same prepared checks for every result, hard material, and saving results before combining.

## Impact

- A round costs about as much as its number of agents. The number the user gives is the approval, and the agent says the number and the model before the start.
- Some lines of `right-size-agents` are shorter, with the same meaning, to keep it under the size limit.

## Temporary names

- `arena`: the skill and its spec. It is pstack's name, which the maintainer mentioned and was not sure of.
