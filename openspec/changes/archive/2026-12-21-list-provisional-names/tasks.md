# Tasks

## 1. Hook

- [x] 1.1 Write `scripts/remind-provisional-names.sh`, and prove in a sandbox that it reminds on a design without the section and stays quiet on one with it.
- [x] 1.2 Run it from a PostToolUse hook in `hooks/hooks.json`, and from the Amp adapter when a turn ends.
- [x] 1.3 Measure the context cost, and update the README, `docs/Context-cost.md` and the `harness-parity` reference.

## 2. Skill

- [x] 2.1 In `skills/naming-things/SKILL.md`, say that approval does not settle names, and that a document ends with one list of its provisional names, with an example line.

## 3. Tests

- [x] 3.1 Write the fix test `evals/naming-things/20261221T1724Z.md`, and run it on Haiku at low effort against the merge base.
- [x] 3.2 Copy it into `evals/naming-things.md` as `## behavior: approved-syntax-names`, and run `scripts/skill-test.sh run naming-things`.
