## 1. The command

- [x] 1.1 Write `skills/questions/SKILL.md`, a command with `disable-model-invocation: true`, marked as a provisional name.
- [x] 1.2 Run `scripts/codex-skill-policy.sh` for its `agents/openai.yaml`.
- [x] 1.3 Add its row to the README catalog.

## 2. Tests

- [x] 2.1 Let `skill-test.sh` start a test in a copy of `evals/fixtures/folders/<name>/`, with `fixture: <name>`.
- [x] 2.2 Add `evals/fixtures/folders/questions-file/`, a scratch folder with three open questions.
- [x] 2.3 Write and pass the feature tests `evals/questions/20261221T042700Z.md`, which lists the questions, and `evals/questions/20261221T042701Z.md`, which answers two of them.
- [x] 2.4 Add the delta of the `skill-tests` spec for `fixture: <name>`.

## 3. Before merging

- [x] 3.1 Settle the command's name, with `settle-names`.
