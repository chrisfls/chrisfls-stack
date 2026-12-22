## Decided from the thread, not the request

The thread knows what it holds: the command it was started with, and any task, child or open question of its own. The request cannot say that reliably, and a caller can forget to say it. So `dispatch` reads the thread's own state after the send, and the request carries no option for it.

## Archive only when it holds nothing else

The archive hides a thread from the list. A thread with work of its own that is hidden loses the user a place to find that work. A thread that stays open after a dispatch costs only one entry in the thread list. So an archive needs a clear case: no other work, and the command has reached a thread. Every other case leaves the thread open.

## When unsure, leave it open

When the conversation does not show whether an earlier task is still open, keeping the thread costs one entry in the list, and archiving it may hide live work. The skill therefore keeps the thread on any doubt.

## Provisional names

- `dispatch-without-keep`: the name of this change folder, which the user has not chosen.
