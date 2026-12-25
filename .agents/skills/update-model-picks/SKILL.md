---
name: update-model-picks
description: Use when a provider releases a new version of a model family that right-size-agents names, such as a new Fable, or when changing which model or thinking level right-size-agents gives a kind of job.
---

# Update model picks

`skills/right-size-agents` says which model does each kind of job. A new version should cost the maintainer one look at one table. Settle each pick by the rules below. Leave as pending decisions only what they do not cover.

## Steps

1. Add the new version to `scores.csv`, next to this file: score and cost at each thinking level, from the provider's announcement and system card.
2. Run `scripts/compare-models.sh "<today's pick>"` for each pick. It lists what beats it, cheapest first. With two picks it compares them. Never count by hand. Haiku has no scores there, so its jobs stay.
3. Choose each new pick by the rules. Check the exceptions and the steps after a failure too.
4. Make the change as `propose-changes` says, with the script's lines in `design.md`. Correct the persistent cases whose pick changed. Landed change tests never run again.
5. In the pull request body, put one table in place of the solutions, with only the jobs that change: today's pick, the new one, the script's line, and where it lands on OpenAI's and Google's models. Name the harness version that starts the new models.
6. Correct each rule here that the release made untrue. When the maintainer corrects a pick, add the reason as a rule, in the same pull request.

## Rules

The spec `agent-sizing` holds the hard limits: no job thinks less on the same model, and no pick loses to a cheaper one. To beat a pick is to score at least as high on every benchmark, and higher on most. Cheaper means on most.

- The aim is the best use of each model. Saving tokens comes second.
- Clear benchmarks win over habit and opinion, the maintainer's too.
- Haiku finds and checks. Sonnet does volume work: changes to code, simple new code, everyday reviews and analysis. Opus does the rest.
- A smaller family takes over volume work, new code included, when it beats today's pick for less money, and does it at high thinking. Planning, insight, judgment, critical work and leading agents stay on Opus even then: they are rare, and no benchmark here measures them.
- New code that stays in its family goes one thinking level down on a new version that still beats today's pick. Never two, so that simple, everyday and hard code stay apart. Other jobs keep their level.
- After a failure, the next pick beats the failed one, or is the same model with more thinking.
- Fable has no job, because Opus 5.6 beat Fable 5.2 for less money. A new Fable that beats Opus at extra high, and is no less honest or careful in its system card, takes totals 8 and 9, and planning that is critical or has no clear requirements, at its lowest level that does. Nothing else, however well it scores. Cost does not count there.
- All providers share one ladder, by position. Where a new pick would make another provider's same model think less, keep its level with one clause, never a list of their own, until its own new version earns the drop.
- Run no trial of your own. Small ones were too easy to tell models apart.
