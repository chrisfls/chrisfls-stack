## Why

`arena` told the agents how their results are judged. Its first proposal gave the reason that the maintainer's agents had known it in both earlier rounds. That was the lead agent's choice in those rounds, not the maintainer's. The maintainer wants the opposite: the agents are there for new ideas, so what decides between results stays with the lead. pstack's `arena`, which this one is adapted from, does the same: its candidates only see the task.

## What changes

- The lead writes the criteria before the start, in the user's order, and keeps them out of the brief and of the material, unless the user says otherwise. The part of the user's request that decides between results stays out of the quote too.
- The brief says what the result must do. It may hold an earlier result to start from, and a few short rules that leave the solution open.
- Each agent competes with the others and improves its own result in rounds.
- The lead judges an idea apart from its form, since the agent never saw the criteria, and makes each part it takes meet them. Where two parts clash, the higher criterion decides.

## Impact

- Results differ more in form, so combining takes more rewriting.
- A user who wants the agents to know the criteria has to say so.

## Temporary names

None.
