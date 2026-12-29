# Tasks

- [x] 1.1 Rewrite `skills/setup-stack/SKILL.md`, with the panel's questions in `references/panel.md`.
- [x] 1.2 Write the questions and the fixed text in `skills/setup-stack/references/instructions.md`, and `scripts/setup-instructions.sh`, which writes it.
- [x] 1.3 Remove `skills/chrisfls-mode`, and make `setup-stack` the parent of the skills it named.
- [x] 1.4 Have `scripts/skill-test.sh` start a prompt that opens with `Instructions: <answers>` with the script's text, and use it in every test that turned the mode on.
- [x] 1.5 Have `scripts/harness-test.sh` check that each app loads the file the script writes.
- [x] 1.6 Update the README's setup and catalog, and `stack-principles`.
- [x] 1.7 Fix the lasting tests that failed on Haiku: make the search the first step in `continue-if-safe`, name the pull request's closing line and what needs no approval in the text itself, and let an agent in a test run `pytest`, push from a clone and edit its pull request.
- [x] 2.1 Pass the change tests `evals/setup-stack/20261229T0350Z.md`, `evals/setup-stack/20261229T0351Z.md`, `evals/setup-stack/20261229T0352Z.md`, `evals/setup-stack/20261229T0310Z.md`, `evals/setup-stack/20261229T0311Z.md`, `evals/setup-stack/20261229T0312Z.md`, `evals/tldr-digest/20261229T0238Z.md`, `evals/pre-commit-checks/20261229T0400Z.md`, `evals/pre-commit-checks/20261229T0801Z.md`, `evals/continue-if-safe/20261229T0630Z.md`, `evals/keep-work-pushed/20261229T0631Z.md` and `evals/stack-principles/20261229T0420Z.md`.
- [x] 2.2 Run the script in a throwaway home folder, with Bash 5 and Bash 3.2: scrambled answers, a missing answer, a linked file, rules around the block, a broken block, and removal.
- [x] 2.3 Run the lasting tests of each skill that the mode turned on, and the weak ones on Opus too.
