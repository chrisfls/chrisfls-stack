# Tasks

- [x] 1.1 Write the rules and steps in `.agents/skills/update-model-picks/SKILL.md`, and list the skill in `AGENTS.md`
- [x] 1.2 Move the scores of the change `picks-for-sonnet-and-opus-5-6` into `scores.csv`
- [x] 1.3 Write `scripts/compare-models.sh`
- [x] 2.1 Persistent test: `evals/update-model-picks.md`
- [x] 2.2 Change tests: `evals/update-model-picks/20261225T083001Z.md` to `20261225T083003Z.md`, and `20261225T223001Z.md`
- [x] 2.3 Let agents that know only the repository do an update for an invented Fable and an invented Sonnet, and fix what they found
- [x] 2.4 Write `references/history.md`, add the `--ladder` mode and the AA Index scores of every Haiku level
- [x] 2.5 Let two agents that do not know the 5.6 picks redo that update from the 5.5 grid. Both got all 24 cells. Reword the rules they found unclear
- [x] 2.6 Let a level that only the AA Index cuts keep read-only analysis in volume, as the change `haiku-for-volume-reading` does
- [x] 2.7 Let an agent that does not know the 5.6 picks redo that update with the rule on volume. It got all 24 cells, analysis and edits in volume, and rating a job
- [ ] 3.1 After merge, archive this change on `master`
