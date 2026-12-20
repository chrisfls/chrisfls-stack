## Why

When `ship-task` splits a large change into stacked branches, it only says to plan a documents branch first, then code branches. It says nothing about where the risky part goes. Reviewers then spread the same attention over every pull request, and a change that a revert cannot undo, such as a migration that drops a column, can land in the middle of the stack, mixed with work that is safe to merge.

## What changes

- `ship-task`, step 2: when planning several code branches, keep each one undoable by a revert, and put whatever a revert cannot undo alone in the last branch, so that careful review goes there. The plan the user approves names that branch.

## Impact

- One bullet in `skills/ship-task/SKILL.md`, which loads only when shipping a ticket or a change. No index or description changes.
- The idea comes from one large feature that landed as a stack ending in its one-way change. Its benefit is asserted, not measured.
