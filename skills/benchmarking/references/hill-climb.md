# Hill-climbs

A hill-climb is a run that pushes one number toward a target in many small changes, such as halving the export's p50. An agent will push any number it can measure, so set up the measurement and the target first.

## Before the first change

- Build the measurement, and check it as "Every number" in `SKILL.md` says.
  - Use data as large and varied as the real data. Generate it, or copy real records only where the project's rules allow it.
  - Measure every path a user waits on, such as a reopen as well as a cold start.
- Agree on a numeric target, such as "p50 under 200 ms", and stop when it is met. When the user gave none, propose one before starting.
- Pick a tag unique to the run, such as `[export-p50]`, and put it in the title and body of every pull request the run opens, so that the set can be found and closed together.

## Each change

- Keep a change only when it moves the number by more than the variation between runs.
- Land each kept change on its own, as a small commit or pull request, as soon as it is measured, instead of one large change at the end.

## A large exploratory branch

- Never merge it whole. Measure which of its changes carry the gain, and land those from the base branch in small pull requests.

## Keeping the gain

- When the user wants the gain kept, propose a CI check on a deterministic proxy, such as an instruction count or a render count, with a ceiling that only moves down. First check that the proxy moves with the time a user waits.
