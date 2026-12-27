## ADDED Requirements

### Requirement: A ratchet has three parts

When a mistake repeats a pattern that a project's code already holds, the `correct` skill SHALL propose a lint rule in CI that bans the pattern, a checked-in list of the existing hits that may only shrink, and a temporary migration skill that is deleted once the list is empty.

#### Scenario: The pattern is in 30 files

- GIVEN a user who says that an agent called `open()` for the fourth time instead of the project's wrapper, as about 30 files already do
- WHEN the agent proposes the fix
- THEN it proposes the lint rule, the list and the migration skill
