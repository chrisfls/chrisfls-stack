## Archive, not settle

T3 Code can settle a thread, which keeps it in the list marked as done, or archive it, which hides it. Amp, Codex and Paseo can only archive. A thread started to pass one command on has nothing left to show once the command is sent: its one-line reply names the target thread, which is where the work goes on. So `dispatch` archives in every harness, and T3 Code behaves like the others.

## When it stays open

`dispatch` archives its thread only after a send succeeded. When no thread or several threads match, or the send fails, the thread stays open, so that the user sees why and can answer there.

## `--keep`

A caller with more work in its thread, such as `orchestrate`, passes `--keep`. The user can pass it too. Under `--keep`, `dispatch` does not offer to start a thread when none matches, because the caller decides what happens next: `orchestrate` starts a child.

## Queue, not steer

A command sent to a thread whose turn still runs waits for that turn to end. Steering the running turn could break the work in progress, so `dispatch` does that only when the user asks.
