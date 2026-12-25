---
name: update-model-picks
description: Use when a provider releases a new version of a model family that right-size-agents names, such as a new Fable, or when changing which model or thinking level right-size-agents gives a kind of job.
---

# Update model picks

`skills/right-size-agents` puts each job on a rung of one ladder of models and thinking levels. A release changes the ladder, seldom the weights. Read `references/history.md` first: it has today's grid.

## Steps

1. Add the new version to `scores.csv`: score and cost at each thinking level, with the AA Index, which covers every family.
2. Run `scripts/compare-models.sh --ladder "<Haiku>" "<Sonnet>" "<Opus>" "<Fable>"` with the newest of each. It prints the rungs, the levels cut because another beats them for less money, and the jumps between models. Never count by hand.
3. Fill in the grid by the rules below, then the exceptions and the steps after a failure.
4. Fit the skill's weights and totals to the grid, as `propose-changes` says. Correct persistent cases whose pick changed.
5. Put the grid in the pull request body, with the old and new pick in each changed cell, and the harness version that starts the new models.
6. Add the release to `history.md`: the ladder, the jumps, the grid, and each correction with its reason. Change the rule that a correction proves wrong, and check that the rules still turn each grid there into the next.

## Rules

Apply each rule to the whole grid, then the next to its result. "Stronger" is further along the ladder. The old pick is the one before the release.

1. A level keeps its cells while it is a rung on the new version, even if a lower level now beats the old one. Only rule 3 makes the same model think less.
2. A cut level gives its cells to the weakest rung that beats it and is stronger than the cell to its left, or else to the top rung. A level cut on the AA Index alone keeps read-only analysis in volume, which that index does not measure. A model left with no job runs only when the user names it.
3. New code goes one rung down, once per release, where that rung beats the old pick.
4. Changing code and driving an app go no higher than Sonnet high, at any cost, if it beats the old pick.
5. Planning, reviews on Opus, deciding for the user, leading agents and critical work, code too, never go below Opus: no benchmark here measures judgment. If their level was cut, they take Opus's next rung up.
6. A new Fable whose system card shows it no less honest or careful than Opus is the top rung, at its weakest level that beats Opus at extra high. It gets only the last cell of planning, and critical or unclear planning.
7. An exception on a cut level takes a cell: rating a job, scanning with judgment; critical or unclear planning and complex decisions, the last of planning. Original ideas join the planning row. A step after a failure stays while its pick beats the failed one, or else adds thinking to the same model.
8. Other providers share the ladder, by position. Where a cell would make their same model think less, keep its level with a clause, never a list of their own.

Clear benchmarks win over habit and opinion, the maintainer's too. Run no trials: small ones rarely tell models apart.
