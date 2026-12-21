# Tasks

## 1. Skill

- [x] 1.1 In `skills/tldr-digest/SKILL.md`, ask a question in the reply once only when it is the only open question and nothing running can report first, and keep every other open question in the questions file. Remove the rule the new ones replace.
- [x] 1.2 Write `skills/tldr-digest/references/questions-file.md`.
- [x] 1.3 Update the README's catalog row.

## 2. Tests

- [x] 2.1 Write the fix test `evals/tldr-digest/20261221T0355Z.md`, which replays the repeated questions, and run it on Haiku at low effort against the merge base.
- [x] 2.2 Copy it into `evals/tldr-digest.md` as `## behavior: questions-file`, and run `scripts/skill-test.sh run tldr-digest`.
