## Why

Agents act on a guess, or ask the user for an example, when a request leaves out what prompted it. The case is often one search away.

- The maintainer asked an agent to make a skill support links. The agent guessed what that meant, then advised closing its own pull request, and asked for an example. The session that had failed was less than an hour older than the request.
- In a code repository, the maintainer said that a rule was raising warnings "for some reason". The agent searched the files and local reports, found nothing, and asked for a real occurrence. It was in a pull request comment, which took a minute to find once the maintainer said where to look.

`check-dont-ask` said to find a fact in "the code, the design, the data, the logs and the history". Agents read that as the repository: in 24 runs of two vague requests, none opened a pull request.

## What changes

- `check-dont-ask` opens with "Look before you ask": when a request leaves out what went wrong, or an example the agent needs, search outside the code for the case before planning, guessing, asking or advising against it. It names where to look, comments first.
- `chrisfls-mode` has the agent start each task with that section, before it reads the code. Without this line, one of the two requests found its case in only 3 of 12 runs.
- `writing-skills` says to find the failure in the user's past sessions before choosing a change to a skill, and to replay it as the change test.
- The tests' stand-in for `gh` returns empty lists of comments and reviews for a pull request that has none, as `gh` does, and two of its pull requests have a comment that holds a case.

## Impact

- A vague request costs one or two searches before the first plan. A complete request, such as a named option with its behavior, sometimes costs one too: 5 of 12 runs.
- With chrisfls mode off, the rule applies only once the agent loads `check-dont-ask`, whose description is unchanged.
- The session note stays as it is. A sentence there, with no other change, brought 1 of 24 runs to the case.
- Other lines of `check-dont-ask` and `writing-skills` are shorter, with the same meaning, to make room.
