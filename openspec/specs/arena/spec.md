# arena Specification

## Purpose

How several agents do the same task blind to each other, and how the lead builds one result from the best parts.

## Requirements

### Requirement: The user sets how many agents compete

`arena` SHALL start three agents, or the number the user gives. It MUST take that number as the approval of its cost, and MUST tell the user in one line, before the start, how many agents run, on which model, and that they can give another number. It MUST NOT add agents or a second round by itself. For a task with one right answer or a small change, it SHALL do the task once and say why, unless the user gave a number.

#### Scenario: No number

- GIVEN a task with many good answers, and no number
- WHEN the user runs `arena`
- THEN three agents start, after a line that says so and that the user can give another number

#### Scenario: A number

- GIVEN the user says "with seven"
- WHEN the user runs `arena`
- THEN seven agents start, with no question about the cost

### Requirement: Every agent works blind from one brief

The agents SHALL get the same brief, apart from the folder each works in. It MUST quote the user's request and say how the results are judged. Each agent MUST be new, and MUST be told not to look for the others' work.

#### Scenario: A thread already works on the task

- GIVEN a thread that already works on the task
- WHEN the user runs `arena` for it
- THEN every agent is new, and that thread gets no brief

### Requirement: The same checks judge every result

The lead SHALL prepare the checks before the start, run them itself on every result, and save every result where no agent writes before it combines them. The checks SHOULD test what a result does, not its inner structure, because they run on the combined result too.

#### Scenario: An agent claims more than its result does

- GIVEN a report that says every check passed
- WHEN the lead judges that result
- THEN it goes by its own run of the checks

### Requirement: The best whole result is the base

The lead SHALL take the best whole result as the base, bring in the better parts of the others one at a time, and run every check again after each. It MUST NOT average the results. It SHALL report what came from which agent, what it left out, and why.

#### Scenario: A weaker result has the best part

- GIVEN the weakest of three results is the only one that covers an undo
- WHEN the lead combines them
- THEN that part is rewritten to fit the base, and the rest of that result stays out
