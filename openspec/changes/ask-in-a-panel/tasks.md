# Tasks

## 1. The panel

- [ ] 1.1 `scripts/setup-panel.sh`: install, status and remove, with the fixed version, its hash and the switches
- [ ] 1.2 `scripts/panel.sh`: ask, open, request, did, outcome and show
- [ ] 1.3 Try both in a sandbox: a temporary `HOME`, two panels, a changed download, a repeated and a reworded question, a summary over two requests, and a picture and a video

## 2. The rule

- [ ] 2.1 `skills/panel/SKILL.md`, hidden, turned on by `chrisfls-mode`
- [ ] 2.2 `tldr-digest` keeps its reply question and questions file only for a machine without a panel
- [ ] 2.3 `skills/harnesses/references/`: which question tool each harness has
- [ ] 2.4 Catalog rows and setup in `README.md`
- [ ] 2.5 Change tests for a question while work goes on, a question that stops everything, and a step that can't be undone

## 3. The net

- [ ] 3.1 `scripts/question-to-panel.sh`, and its Stop hook in `hooks/hooks.json`
- [ ] 3.2 Replay it on real last messages, and count the ones it flags wrongly

## 4. Land it

- [ ] 4.1 Run the change tests and the persistent cases of the changed skills, and commit `evals.jsonl`
- [ ] 4.2 Try it from Claude Code, Codex and Antigravity: ask, go on, answer, and see the thread wake
