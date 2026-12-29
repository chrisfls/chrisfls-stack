## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: The best whole result is the base

When it combines, the lead SHALL take the best whole result as the base, bring in the better parts of the others one at a time, and run every check again after each. It MUST NOT average the results. It SHALL report what came from which agent, what it left out, and why.

#### Scenario: A weaker result has the best part

- GIVEN the weakest of three results is the only one that covers an undo
- WHEN the lead combines them
- THEN that part is rewritten to fit the base, and the rest of that result stays out
