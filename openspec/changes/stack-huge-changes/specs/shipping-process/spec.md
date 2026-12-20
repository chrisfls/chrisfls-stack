## ADDED Requirements

### Requirement: A stack's one-way door comes late, unless the design needs it earlier

When a shipped change splits into several code branches, the plan SHALL put each part that a revert cannot undo, such as a migration that drops a column or deletes data, or a removed public interface, in a branch of its own. It SHALL place that branch among the last of the stack, and earlier when that is the better design, such as before the branches that rely on it.

#### Scenario: A large change that drops a column

- GIVEN a change of more than 500 lines that includes a migration that drops a column no other branch needs
- WHEN the agent plans its branches
- THEN the plan puts the migration in its own branch, after the branches that a revert undoes

#### Scenario: A deletion that later branches rely on

- GIVEN a change of more than 500 lines whose later code, such as an upsert that needs a unique index, relies on a migration that deletes duplicate rows
- WHEN the agent plans its branches
- THEN the plan puts the migration in its own branch, before the branches that rely on it
