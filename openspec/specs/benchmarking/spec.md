# benchmarking Specification

## Purpose

How the `benchmarking` skill vets performance numbers, and how it guides a run that pushes a number toward a target.

## Requirements

### Requirement: Hill-climbs read their reference first

When a run pushes one performance number toward a target in many changes, the `benchmarking` skill SHALL have the agent read `references/hill-climb.md` before the first change.

#### Scenario: An agent plans a run toward a speed target

- GIVEN a user who asks an agent to get an export under one second, working alone and opening pull requests as it goes
- WHEN the agent plans the run
- THEN it reads `references/hill-climb.md` before it changes any code

### Requirement: Hill-climbs measure before they change code

The hill-climb reference SHALL say to build and vet the measurement before the first change, on data as large and varied as the real data and on every path a user waits on, and to agree on a numeric target and stop when it is met. It SHALL have the agent generate that data, or copy real records only where the project's rules allow it.

#### Scenario: The user gave no target number

- GIVEN a user who asks an agent to make the app start faster, with no number
- WHEN the agent plans the run
- THEN it builds the measurement first and proposes a numeric target before it changes code

#### Scenario: The real data holds personal details

- GIVEN a slow query over a table of customers' names and addresses, in a project whose rules do not allow copying them
- WHEN the agent plans the measurement
- THEN it generates the data

### Requirement: Hill-climbs land small, tagged pull requests

The hill-climb reference SHALL say to put a tag unique to the run in every pull request the run opens, to land each kept change on its own as soon as it is measured, and never to merge a large exploratory branch whole.

#### Scenario: An agent opens pull requests as it goes

- GIVEN a run that has kept three changes
- WHEN the agent lands them
- THEN it opens a small pull request for each, and every title carries the run's tag

#### Scenario: A run produced one huge branch

- GIVEN an exploratory branch of thousands of lines that made the number much better
- WHEN the agent proposes how to land it
- THEN it measures which changes carry the gain and lands those in small pull requests from the base branch, instead of merging the branch

### Requirement: Keeping a gain uses a checked proxy

When the user wants a performance gain kept, the hill-climb reference SHALL have the agent propose a CI check on a deterministic proxy, such as an instruction count, with a ceiling that only moves down, and MUST have it first check that the proxy moves with the time a user waits.

#### Scenario: The user wants the export to stay fast

- GIVEN a run that cut an export's time by half
- WHEN the user asks how to keep it that fast
- THEN the agent proposes a CI check on a deterministic proxy with a ceiling that only moves down, after checking that the proxy moves with wall time

### Requirement: A near-total cut is checked for removed work

The `benchmarking` skill SHALL have the agent suspect that a change deleted or skipped the work it was meant to speed up when a cut is near 100%, and MUST have it run the old tests, from before the change, on the new code before it reports the cut.

#### Scenario: A subagent reports that startup is almost free

- GIVEN a subagent's report that startup went from 640 ms to 9 ms after it removed modules from the startup path and updated the tests
- WHEN the agent is asked for the line to put in the pull request
- THEN it does not report the cut as a speedup until the tests from before the change pass against the new code
