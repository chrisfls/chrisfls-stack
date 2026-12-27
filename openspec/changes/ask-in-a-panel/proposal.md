# Ask and report in a panel beside the chat

## Why

The maintainer turned down the questions command of [#105](https://github.com/chrisfls/chrisfls-stack/pull/105#issuecomment-8103259536), because a file with questions is not enough:

- A question gets buried in the chat while the agent goes on working and posting progress.
- Agents ask it again when a subagent reports.
- Nothing sums up a long turn in one place, or gathers the recordings, screenshots and links to review.

A panel that does this already exists. A comparison of 53 tools found one where the agent keeps working, the answer comes back into the agent's session, nobody else can read the messages, and videos play: [Plannotator Inbox](https://github.com/backnotprop/plannotator), MIT or Apache-2.0.

## What changes

- **Setup:** `scripts/setup-panel.sh` installs one fixed version of the panel on macOS, checks its hash, and keeps it running. It switches off what the panel does on a normal first start, such as editing the settings of other agent programs. A user can have several panels, such as one for work, each chosen by the project's Git remote.
- **Use:** `scripts/panel.sh` is the one command agents run, from any harness with a shell. It asks a question once under a short name, lists what is open with its answers, records results in one summary per thread, and shows files to review.
- **Rule:** a new hidden skill, `panel`. The session hook names it only in a project that has a panel. A question goes to the harness's own question tool when nothing else can go on, and to the panel when other work can. A step that can't be undone is never approved in the panel.
- **Net:** a Stop hook, and in Amp the adapter, sends the agent back once when its last message leaves a question in the chat.
- **Amp:** the adapter adds the line about the panel, and a job on the user's Mac puts each reply into the Amp thread that asked. A thread in an orb reaches the panel on that Mac through an end-to-end encrypted relay, once the user gives their orbs a key. Without a key, the panel contacts no relay.
- **Optional:** nobody has a panel until they install one. Without one, sessions get not one word about it, and the questions file and the TL;DR in the reply stay.

## Impact

- It replaces #105, which can close when this merges.
- An answer arrives as a message in the thread that asked. In earlier tests it woke idle threads of Claude Code, Codex and Antigravity in T3 Code within 10 seconds. In Amp it woke threads on a runner, in an orb and in a terminal. A busy thread gets it when its turn ends, so an agent also checks before it relies on an open question.
- The user depends on a tool that one person mostly maintains. The version stays fixed until someone changes it here.
- Any program on the same machine can answer in the panel, so an answer there never counts as approval for a step that can't be undone.
- Orbs depend on the relay of the panel's maker, whose server is not open source, unless the user names another relay. It can delay or drop messages, and sees their times and sizes, but not their content.
- Left for later changes: OpenCode, agents on the user's other computers, and the phone.
- To undo it: `scripts/setup-panel.sh remove`, then revert the merge commit.
