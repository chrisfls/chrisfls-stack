# best-of Specification

## Purpose

How several agents do the same task blind to each other, and how the user gets the best result: by choosing one, or with the best parts combined.

## Requirements

### Requirement: The user sets how many agents compete

`best-of` SHALL start three agents, or the number the user gives. It MUST take that number as the approval of its cost, and MUST tell the user in one line, before the start, how many agents run, on which model, and that they can give another number. It MUST NOT add agents or a second round by itself. For a task with one right answer or a small change, it SHALL do the task once and say why, unless the user gave a number.

#### Scenario: No number

- GIVEN a task with many good answers, and no number
- WHEN the user runs `best-of`
- THEN three agents start, after a line that says so and that the user can give another number

#### Scenario: A number

- GIVEN the user says "with seven"
- WHEN the user runs `best-of`
- THEN seven agents start, with no question about the cost

### Requirement: Every agent works blind from one brief

The agents SHALL get the same brief, apart from the folder each works in. It MUST quote the user's request and say what the result must do. It MAY hold an earlier result to start from, and a few short rules that leave the solution open. Each agent MUST be new, and MUST be told not to look for the others' work.

#### Scenario: A thread already works on the task

- GIVEN a thread that already works on the task
- WHEN the user runs `best-of` for it
- THEN every agent is new, and that thread gets no brief

### Requirement: What decides between results stays with the lead

The lead SHALL write the criteria before the start, ranked as the user ranks them. What the user wants the result to match or follow is a criterion. The brief and the material MUST NOT give a criterion away, not even in the quote of the user's request, unless the user wants the agents to know. The lead MUST NOT drop an idea only because it misses a criterion, and SHALL make each part it takes meet them.

#### Scenario: The user ranks what decides

- GIVEN a request that says which of two style guides comes first
- WHEN the lead writes the brief
- THEN the brief names neither guide, and the lead judges and combines by that order

### Requirement: The same checks judge every result

The lead SHALL prepare the checks before the start, run them itself on every result, and save every result where no agent writes before it combines them. The checks SHOULD test what a result does, not its inner structure, because they run on the combined result too.

#### Scenario: An agent claims more than its result does

- GIVEN a report that says every check passed
- WHEN the lead judges that result
- THEN it goes by its own run of the checks

### Requirement: The user chooses, unless the call asks to combine

`best-of` SHALL end with every result shown with its strong and weak parts, and the one the lead would take. The user chooses. It MUST combine the results only when the user asks for it, with `& combine` or `& join` after the number or in plain words. The line before the start MUST say that the user can ask for it.

#### Scenario: A call without combining

- GIVEN `best-of` with a task and nothing else
- WHEN the three agents are done
- THEN the user gets all three results whole, with the lead's pick, and no combined one

#### Scenario: A call that combines

- GIVEN `best-of 2 & join` with a task
- WHEN the two agents are done
- THEN the user gets one result with the best parts of both

### Requirement: The best whole result is the base

When it combines, the lead SHALL take the best whole result as the base, bring in the better parts of the others one at a time, and run every check again after each. It MUST NOT average the results. It SHALL report what came from which agent, what it left out, and why.

#### Scenario: A weaker result has the best part

- GIVEN the weakest of three results is the only one that covers an undo
- WHEN the lead combines them
- THEN that part is rewritten to fit the base, and the rest of that result stays out
