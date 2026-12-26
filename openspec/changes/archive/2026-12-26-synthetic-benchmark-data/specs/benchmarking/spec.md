## MODIFIED Requirements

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
