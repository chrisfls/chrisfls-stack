## ADDED Requirements

### Requirement: Several agents on the same task lead to arena

`right-size-agents` SHALL name `arena` for several agents on the same task, so that a request in plain words finds it.

#### Scenario: The user never says arena

- GIVEN the user asks for four subagents to write the same text blind, and for one text from the best of them
- WHEN the agent sizes the subagents
- THEN it reads `arena` and runs the round as it says
