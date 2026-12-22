## Why

The maintainer asked an agent to make a skill support links. The agent guessed what that meant, built rules for it, and then advised closing its own pull request, because its tests passed without the change. It asked the maintainer for an example. The session that had failed was less than an hour older than the request, and one search of the past sessions found it. The cause was a different line of the skill, which the agent's change had left in place.

`writing-skills` already said to add a rule only for a failure agents have shown. It did not say to go and look for the failure.

## What changes

- `writing-skills` says to find the failure in the user's past sessions before choosing a change, even for a request worded as a feature, and to replay it as the change test.
- The agent asks the user for an example, or advises against the change, only when that search finds no case.

## Impact

- Each skill change starts with a search of the past sessions, which costs a few tool calls.
- A real feature request, with no failure behind it, costs that search and one question.
- Some lines of `writing-skills` are shorter, with the same meaning, to make room.
