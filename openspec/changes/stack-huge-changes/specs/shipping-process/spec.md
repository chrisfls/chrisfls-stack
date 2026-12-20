## ADDED Requirements

### Requirement: A stack ends in its one-way door

When a shipped change splits into several code branches, the plan SHALL make every branch but the last undoable by a revert, and SHALL put each part that a revert cannot undo, such as a migration that drops a column or deletes data, or a removed public interface, alone in the last branch.

#### Scenario: A large change that drops a column

- GIVEN a change of more than 500 lines that includes a migration that drops a column
- WHEN the agent plans its branches
- THEN the plan puts the migration alone in the last code branch
- AND says that every earlier branch can be undone by a revert
