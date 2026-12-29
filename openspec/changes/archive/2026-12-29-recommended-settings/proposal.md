# Choose the recommended settings, or each one

## Why

`chrisfls-mode` turned six behaviors on together, one conversation at a time, and only as a whole. To have them always, or only some, a user had to write their own instructions, in words of their own. `setup-stack` guided each user to where agents ask questions, but said nothing of these behaviors.

The maintainer wants the setup to ask for them too, and to remove the mode. The text that a choice adds must be the same for everyone, so no model may write it.

## What changes

- **`setup-stack`** first asks: the recommended settings, or each one? The recommended ones are all six behaviors, with questions in the chat. A user who wants to choose gets a yes or no question for each, then where questions go.
- **`scripts/setup-instructions.sh`**, new, makes the text from fixed lines for each yes, and writes it as a block into the instructions of the user's apps, after the user saw it and said yes. The same answers always give the same text.
- **`chrisfls-mode`** is gone. The skills it turned on stay as they are.
- The skill tests that turned the mode on start with the script's text instead, through a first line `Instructions: recommended`.
- **`continue-if-safe`** makes the search the first step of each task. Without the mode, Haiku saw a flaw in the code, made up an example and never looked for the case. In every failed run that was read, it had not run `find-case.sh`.
- **The fixed text** itself says how to close a reply about a pull request, and that a comment only the user sees needs no approval. It names the skills to read as the first tool calls, before any search. With longer sentences there, agents opened the skill they needed in only 6 of 20 runs of one test, so each stays short.
- **`pre-commit-checks`** has the agent write the missing test, and run it before the commit, when no test covers a change to what the code does. Agents had read "run only the tests that cover the change" as "run none", and committed after a script of their own. With the same fixed text, the old rule passes 25 of 30 runs of that test, and the new one 21 of 21.
- **The tests' made-up world** can now run the app's tests, push from a clone and edit the user's pull request. Agents spent their replies on those blocks instead of on what the test checks. A behavior case that starts with the user's instructions judges only what the agent does, not whether it opened the skill.
- The guide to the panel covers cloud machines that call a panel on a server, with no relay.

## Impact

- Whoever typed `/chrisfls-stack:chrisfls-mode` runs `/chrisfls-stack:setup-stack` once instead. To drop a part in one conversation, they say so.
- A layer plugin that turns the mode on in its `session-context.md` must change with this: `setup-instructions.sh write ./session-context.md recommended` puts the text there.
- Only the user starts the command, so the plugin costs a session no context until the user says yes. The recommended text costs about 500 tokens a conversation, plus the skills it has the agent read.
- A renamed skill leaves an old name in the user's block. `setup-instructions.sh status` then says "old text", and running the command again replaces it.
- To undo it, revert the merge commit, and run `setup-instructions.sh remove` first where the block was written.

## Temporary names

- `recommended-settings`: this change folder and its branch.
- `setup-instructions.sh`: the script.
- `digest`, `questions`, `answers`, `push`, `plain` and `initiative`: the parts.
