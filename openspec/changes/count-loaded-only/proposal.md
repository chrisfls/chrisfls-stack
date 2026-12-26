# Count only what a session loads, and ask nothing about the count

## Why

`check-context-cost.sh` counts all of `hooks/hooks.json`, though a session pays only for what its SessionStart entries add. So a pull request that adds any other hook has to change the count line of `README.md`, which then conflicts with every pull request that changes a listed skill. An agent told the maintainer that two open pull requests conflicted on that line, and that whichever was merged second needed it set by hand.

## What changes

- The check counts the SessionStart entries of `hooks/hooks.json` in place of the whole file.
- The pull request template leaves a conflict on the count out of "Merging it", and `AGENTS.md` says never to name one, but to merge and rerun the script. It is not a skill rule: `check-dont-ask` had no room for it, and its test model wrote the conflict into a pull request body with the rule or without.

## Impact

- The recorded count goes from 3506 to 3172 characters. The stated cost in tokens stays, because nothing a session loads changes.
- An open pull request that changes the count line conflicts once with this change, and reruns the check's script to settle it.
- Two pull requests that both change listed skills or the session context still conflict on the line. The template and `AGENTS.md` cover that case.
- To undo it, revert the commits.
