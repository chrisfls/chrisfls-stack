# Guide each user through the optional parts

## Why

The panel for questions is optional, but choosing it means reading a long README section and building a command by hand. For cloud machines, a user who names no relay gets that of the panel's maker without being asked. The maintainer wants each user to be guided to a choice of their own, pushed to nothing, and dependent on nobody else's servers.

## What changes

- **`setup-stack`**, a new command, asks one question at a time: the chat, which stays the default, or a panel, then where it runs, for which projects, and whether other devices and cloud machines reach it.
- It passes the relay that the user chose, always by name, and offers none that it found elsewhere.
- The README names the command first, and keeps the commands behind it.

## Impact

- Only the user starts it, so it costs a session no context.
- No script changes. `setup-panel.sh cloud` without `--relay` still uses the maker's relay for whoever runs it by hand.
- To undo it, revert the merge commit.

## Provisional names

- `setup-stack`: the skill, this change folder and its branch.
