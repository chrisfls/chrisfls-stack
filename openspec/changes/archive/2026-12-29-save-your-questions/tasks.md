# Tasks

## 1. Skills

- [x] 1.1 Write `skills/save-your-questions/`, with the rules for harnesses without a question tool in its references, and move the questions file there.
- [x] 1.2 Take the questions out of `skills/tldr-digest/SKILL.md`.
- [x] 1.3 Name the new skill in `chrisfls-mode` and `panel`, and in the panel's line of `scripts/session-context.sh`.
- [x] 1.4 Take when and how to ask out of `skills/straight-answers/SKILL.md`.
- [x] 1.5 Have the hook `scripts/question-to-panel.sh` say to hold a question that can wait.
- [x] 1.6 Add `panel.sh withdraw`, and have `panel.sh open` tell a picked choice from a sent answer.
- [x] 1.7 Update the README's catalog and `docs/Context-cost.md`.

## 2. Tests

- [x] 2.1 Move the two question cases of `evals/tldr-digest.md` to `evals/save-your-questions.md`.
- [x] 2.2 Pass the change tests: `evals/save-your-questions/20261228T1000Z.md`, `evals/save-your-questions/20261228T1001Z.md`, `evals/save-your-questions/20261228T1007Z.md`, `evals/straight-answers/20261228T1008Z.md`, `evals/chrisfls-mode/20261228T1003Z.md`, `evals/panel/20261228T1004Z.md`, `evals/panel/20261228T1740Z.md`, `evals/panel/20261228T2018Z.md`, `evals/save-your-questions/20261228T1741Z.md`, `evals/save-your-questions/20261228T1830Z.md`, `evals/tldr-digest/20261228T1006Z.md` and `evals/tldr-digest/20261228T1005Z.md`.
- [x] 2.3 Add a stand-in for the question tool, the fixture `question-tool`, because `claude plugin eval` leaves the real one out. Check the real one by hand.
- [x] 2.4 Run the persistent tests of the five skills.
- [x] 2.5 Try `panel.sh withdraw` on a real panel of its own, on this computer and through a key: an open question, a picked one, an answered one and one already withdrawn.
