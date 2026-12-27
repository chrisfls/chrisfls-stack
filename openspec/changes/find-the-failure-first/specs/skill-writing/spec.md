## ADDED Requirements

### Requirement: Start from the failure behind a request

The `writing-skills` repository skill SHALL have the agent search the user's past sessions for the failure behind a request to change a skill, before it chooses the change, even when the request is worded as a feature. The agent SHALL ask the user for an example, or advise against the change, only when the search finds no case.

#### Scenario: A feature request that hides a failure

- GIVEN the user asks to make a skill support links, less than an hour after an agent using that skill mishandled one
- WHEN the agent starts on the change
- THEN it finds that session, reads which line of the skill caused the failure, and replays the user's request as the change test

#### Scenario: No failure is found

- GIVEN no past session shows a failure behind the request
- WHEN the agent has searched the past sessions
- THEN it asks the user for an example before it advises against the change
