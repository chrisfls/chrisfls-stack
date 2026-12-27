# Update the model picks from written rules

## Why

Setting the picks of `right-size-agents` for Sonnet 5.6 and Opus 5.6 took the maintainer about an hour, over seven versions of one pull request. No file said by which rules a model gets a job, so each version brought out one more rule: never less thinking on the same model, one ladder for every provider, benchmarks over habit, Opus for what is rare and matters more. The agent also miscounted on how many benchmarks a pick was cheaper.

A new Fable, and a new version from any provider, will need the same work.

## What changes

- A repository skill, `update-model-picks`, holds the steps and those rules. The rules take the grid of jobs from one release to the next. The maintainer gets that grid, in the pull request.
- `scores.csv`, next to the skill, holds the score and cost of each model at each thinking level.
- `scripts/compare-models.sh --ladder` prints the levels worth using, the levels another one beats for less money, and where each model jumps to the next. It also compares two picks, or lists all that beat one, so that nobody counts by hand.
- `references/history.md` holds how the picks came to be: the ladder, the jumps and the grid of each release, and each correction by the maintainer with the rule it became.
- A changed rule must still turn each grid there into the next one.

## Impact

- Changes the capability `agent-sizing`. See the delta.
- Builds on the change `picks-for-sonnet-and-opus-5-6`, whose requirements the skill points at.
- Nothing starts the update on its own. Someone has to say that a new version is out.

## Provisional names

- `update-model-picks`, the repository skill
- `compare-models.sh`, the script
