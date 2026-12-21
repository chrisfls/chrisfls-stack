## Why

To send a command to the thread that already holds an issue's or a pull request's context, the user has to find that thread among many, open it, and type the command there. A new thread for the command would start without that context. And a thread that the user starts only to pass a command on stays in the thread list after its one message.

`orchestrate` messages threads its own way. It sends tasks, answers and follow-up work to its children through each harness's steps for leading child threads, apart from the steps for handing work to another thread, and it has no step to find a thread it did not start, such as one the user opened earlier on the same pull request. Two ways to message a thread drift apart, and the one in `orchestrate` can start a second thread on work that another thread already holds.

Issue: https://github.com/chrisfls/chrisfls-stack/issues/95

## What changes

- A new `dispatch` command skill finds the thread that works on an issue, a pull request or a subject, sends it the user's command as a new turn, and then archives its own thread.
- When several threads match and none is clearly the one, `dispatch` asks the user whether to send the command to the closest of them or to a new thread. A thread linked to the issue or pull request, or on its branch, is clearly the one when the others only mention it.
- Its `--keep` option leaves its own thread as it is.
- `dispatch` also takes a thread's link or ID as its target, such as a child, and sends to that thread without a search.
- `orchestrate` sends every message to another thread, such as a task, an answer, follow-up work or another child's result, with `dispatch` and `--keep`. Before it starts a child for an issue, a pull request or a subject, `dispatch` looks for a thread that already works on it, and `orchestrate` starts a child only when none does, or when the user picks a new thread.
- In every harness file, the steps that message a child move from "Lead child threads" to "Hand work to another thread", so that each harness has one way to message a thread.
- `harnesses` gets a new operation, "Archive this thread", in every harness file, with a fallback where the harness has no way to do it.
- The T3 Code and Amp entries say how to match a thread to a pull request or an issue, and T3 Code's says to queue a message rather than steer a running turn.
- The Claude Code entry says what to do when the session to send to is not running: give the user `claude --resume` with its ID and the command.

## Impact

- A thread started for `dispatch` alone leaves nothing in the thread list once its command is sent.
- Threads talk to each other one way, under `orchestrate` too, so a fix to how a harness sends a message lands in one entry.
- Harnesses without a way to archive a thread, Claude Code on its own, Orca and Antigravity, end the turn instead.
- `dispatch` works in every harness the stack supports, because each harness file gives a way, or a fallback that asks the user, to find a thread, send to it, start one and archive one.
