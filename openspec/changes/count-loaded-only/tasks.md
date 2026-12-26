# Tasks

- [x] 1.1 Count only the SessionStart entries of `hooks/hooks.json`
- [x] 1.2 Add the line about the count to `AGENTS.md`, and the one in the pull request template
- [x] 1.3 Run a prompt that asks for a pull request body 3 times on Sonnet with the change and 3 times without it
  - The `AGENTS.md` line alone had no effect: every body named the conflict.
  - With the template line too: 0 of 3 bodies name the conflict, against 3 of 3 without the change. The replies still say, after the body, that it was left out.
- [x] 1.4 Change tests: none, because no skill changes
