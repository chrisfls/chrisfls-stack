## Why

To send a command to the thread that already holds an issue's or a pull request's context, the user has to find that thread among many, open it, and type the command there. A new thread for the command would start without that context. And a thread that the user starts only to pass a command on stays in the thread list after its one message.

`orchestrate` has a similar gap. It sends follow-up work to the child that holds its context, but it has no step to find a thread it did not start, such as one the user opened earlier on the same pull request, so it may start a second thread on the same work.

Issue: https://github.com/chrisfls/chrisfls-stack/issues/95

## What changes

- A new `dispatch` command skill finds the thread that works on an issue, a pull request or a subject, sends it the user's command as a new turn, and then archives its own thread.
- Its `--keep` option leaves its own thread as it is.
- `orchestrate` runs `dispatch` with `--keep` before it starts a child for an issue, a pull request or a subject, and starts a child only when no thread works on it.
- `harnesses` gets a new operation, "Archive this thread", in every harness file, with a fallback where the harness has no way to do it.
- The T3 Code and Amp entries say how to match a thread to a pull request or an issue, and T3 Code's says to queue a message rather than steer a running turn.

## Impact

- A thread started for `dispatch` alone leaves nothing in the thread list once its command is sent.
- Harnesses without a way to archive a thread, Claude Code on its own, Orca and Antigravity, end the turn instead.
