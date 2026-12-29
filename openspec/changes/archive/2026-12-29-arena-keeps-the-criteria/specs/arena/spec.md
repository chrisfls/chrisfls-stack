## ADDED Requirements

### Requirement: What decides between results stays with the lead

The lead SHALL write the criteria before the start, ranked as the user ranks them. What the user wants the result to match or follow is a criterion. The brief and the material MUST NOT give a criterion away, not even in the quote of the user's request, unless the user wants the agents to know. The lead MUST NOT drop an idea only because it misses a criterion, and SHALL make each part it takes meet them.

#### Scenario: The user ranks what decides

- GIVEN a request that says which of two style guides comes first
- WHEN the lead writes the brief
- THEN the brief names neither guide, and the lead judges and combines by that order

## MODIFIED Requirements

### Requirement: Every agent works blind from one brief

The agents SHALL get the same brief, apart from the folder each works in. It MUST quote the user's request and say what the result must do. It MAY hold an earlier result to start from, and a few short rules that leave the solution open. Each agent MUST be new, and MUST be told not to look for the others' work.

#### Scenario: A thread already works on the task

- GIVEN a thread that already works on the task
- WHEN the user runs `arena` for it
- THEN every agent is new, and that thread gets no brief
