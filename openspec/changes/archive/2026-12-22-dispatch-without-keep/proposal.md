## Why

`dispatch` has a `--keep` option. Without it, `dispatch` archives its own thread after the send. With it, the thread stays open. The caller has to know which to pass, and it has to pass it every time. `orchestrate` passes `--keep` for every message, because its thread leads child threads. Any other thread that runs `dispatch` while it holds work of its own must pass it too, and one that forgets archives a thread that still has work.

The option asks the caller for a fact the thread already knows: whether it holds other work.

Issue: https://github.com/chrisfls/chrisfls-stack/issues/116

## What changes

- `dispatch` drops `--keep`. After the send, it archives its own thread only when the thread holds no other work and the command has reached a thread. Other work is anything in the thread besides the command: a task in progress, child threads it leads or waits on, or an open question for the user.
- When the thread's state is unclear, `dispatch` leaves the thread open.
- When no thread matches and the thread holds no other work, `dispatch` starts a thread at once with the command as its brief, without asking, and says so in its reply. When the thread holds other work, `dispatch` starts none and leaves the start to that work, so that `orchestrate` starts its one child and a task never gets two threads.
- `orchestrate` sends its messages with `dispatch` and no option.
- The `dispatch` entry in the README catalog says that the thread is archived when it holds no other work.

## Impact

- A thread started only to pass a command on is still archived after the send, with no option to pass.
- A thread with work of its own, such as an orchestrating thread, stays open without any option.
- Existing callers that pass `--keep` lose the option. The only caller in the stack is `orchestrate`, which this change updates.
- The change test that passes `--keep` (`evals/dispatch/20261220T195028Z.md`) tests the removed option. It stays as the record of the archived change, and the new change tests replace it for the current behavior.
