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
- [x] 2.4 Change tests: `evals/panel/20261227T0230Z.md`, a question while work goes on, with `chrisfls-mode` on; `evals/panel/20261227T0231Z.md`, a deletion that can't be undone; and `evals/panel/20261227T1011Z.md`, a question that stops all work, without a question tool. The eval sandbox offers no question tool, so check the same question with one by hand in Claude Code
- [x] 2.5 Compare the session context with the one on the default branch: no panel, a panel for another project, and a panel for this one

## 3. The net

- [x] 3.1 `scripts/question-to-panel.sh`, and its Stop hook in `hooks/hooks.json`
- [x] 3.2 Replay it on real last messages, and count the ones it flags wrongly

## 4. Amp

- [x] 4.1 `panel.sh watch` and its job: put each reply into the Amp thread that asked
- [x] 4.2 `setup-panel.sh cloud`: a key for cloud machines, the relay's address, and no relay without a key
- [x] 4.3 `amp/index.ts`: the line about the panel, and the check of the last message
- [x] 4.4 Try it with real threads on a runner, in an orb and in a terminal: ask, show a picture, end the turn, answer on the page, and see the thread go on
- [x] 4.5 Fix test: `evals/harness-parity/20261227T1105Z.md`, how the line about the panel reaches Amp
- [x] 4.6 Try what must fail: an ended key, a project the panel doesn't take, an Amp thread that is gone, and Amp without a login

## 5. Land it

- [x] 5.1 Run the change tests and the persistent cases of the changed skills, and commit `evals.jsonl`
- [x] 5.2 Try it from Claude Code, Codex and Antigravity in T3 Code: ask, end the turn, answer on the page, and see the thread wake
