## ADDED Requirements

### Requirement: The user hears about input a skill never asks for

The `writing-skills` repository skill SHALL have the agent write, in a skill that accepts input it never asks for, that the agent tells the user once that they can give it.

#### Scenario: Pronouns the agent must not ask for

- GIVEN a request for a skill that uses a person's pronouns only when their profile states them or the user gives them, and never asks for them
- WHEN the agent drafts the skill
- THEN the skill has its agent tell the user once that they can give pronouns
- AND it still never asks for them
