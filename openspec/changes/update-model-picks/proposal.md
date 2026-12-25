# Update the model picks from written rules

## Why

Setting the picks of `right-size-agents` for Sonnet 5.6 and Opus 5.6 took the maintainer about an hour, over seven versions of one pull request. No file said by which rules a model gets a job, so each version brought out one more rule: never less thinking on the same model, one ladder for every provider, benchmarks over habit, Opus for what is rare and matters more. The agent also miscounted on how many benchmarks a pick was cheaper.

A new Fable, and a new version from any provider, will need the same work.

## What changes

- A repository skill, `update-model-picks`, holds those rules and the steps. The maintainer gets one table of the jobs that change, in the pull request.
- `scores.csv`, next to the skill, holds the score and cost of each model at each thinking level.
- `scripts/compare-models.sh` compares two picks, or lists all that beat one, so that nobody counts by hand.
- Each correction by the maintainer becomes a rule in the skill, so that it is made once.

## Impact

- Changes the capability `agent-sizing`. See the delta.
- Builds on the change `picks-for-sonnet-and-opus-5-6`, whose requirements the skill points at.
- Nothing starts the update on its own. Someone has to say that a new version is out.

## Provisional names

- `update-model-picks`, the repository skill
- `compare-models.sh`, the script
