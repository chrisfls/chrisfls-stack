# Tasks

## 1. The panel

- [x] 1.1 `scripts/setup-panel.sh`: install, status and remove, with the fixed version, its hash and the switches
- [x] 1.2 `scripts/panel.sh`: ask, open, request, did, outcome and show
- [x] 1.3 Try both in a sandbox: a temporary `HOME`, two panels, a changed download, a repeated and a reworded question, a summary over two requests, and a picture and a video

- [x] 1.4 An address on a private network: open and answer there, from other computers too, and refuse other names, other sites and an address of another computer

## 2. The rule

- [x] 2.1 `skills/panel/SKILL.md`, hidden, named by `session-context.sh` only in a project that has a panel
- [x] 2.2 `chrisfls-mode` and `tldr-digest` stay as they were, so nothing mentions the panel where there is none
- [x] 2.3 Catalog rows and setup in `README.md`
- [x] 2.4 Change tests: `evals/panel/20261227T0230Z.md`, a question while work goes on, with `chrisfls-mode` on; and `evals/panel/20261227T0231Z.md`, a deletion that can't be undone
- [x] 2.5 Compare the session context with the one on the default branch: no panel, a panel for another project, and a panel for this one

## 3. The net

- [x] 3.1 `scripts/question-to-panel.sh`, and its Stop hook in `hooks/hooks.json`
- [x] 3.2 Replay it on real last messages, and count the ones it flags wrongly

## 4. Land it

- [x] 4.1 Run the change tests and the persistent cases of the changed skills, and commit `evals.jsonl`
- [x] 4.2 Try it from Claude Code, Codex and Antigravity in T3 Code: ask, end the turn, answer on the page, and see the thread wake
