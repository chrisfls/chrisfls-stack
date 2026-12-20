## Archive, not settle

T3 Code can settle a thread, which moves it to a Settled shelf until it has new activity, or archive it, which hides it. Amp, Codex and Paseo can only archive. A dispatch is fire and forget: once the command is sent, its thread has nothing left to show, and its one-line reply names the target thread, which is where the work goes on. So the maintainer chose archive, in every harness, and T3 Code behaves like the others.

## When it stays open

`dispatch` archives its thread only once the command has reached a thread. While it waits for the user, such as to pick between threads or to start a session the harness cannot start, and when the send fails, the thread stays open, so that the user sees why and can answer there.

## Ask only when it is unclear

A thread linked to the issue or pull request, or on its branch, is clearly the one, and `dispatch` sends to it without asking. Only when several threads match about as well does it ask, and then it offers the two choices the user most likely wants: the closest thread, or a new one. The other matches stay listed, so that the user can still pick one of them.

## `--keep`

A caller with more work in its thread, such as `orchestrate`, passes `--keep`. The user can pass it too. Under `--keep`, `dispatch` does not start a thread itself, when none matches or the user picks a new one, because the caller decides what happens next: `orchestrate` starts a child.

## One way to message a thread

`orchestrate` used to message its children through "Lead child threads", and `dispatch` messaged other threads through "Hand work to another thread": two entries in each harness for the same act, which drift apart. The maintainer asked for one way for threads to talk to each other, also under `orchestrate`. So `orchestrate` sends every message through `dispatch`, and "Hand work to another thread" holds every way to message a thread, a child included. "Lead child threads" keeps what only a lead does: starting children, hearing from them, reading them and stopping them. A target that is a thread's link or ID skips the search, so that a message to a known child costs no more than before.

## Queue, not steer

A command sent to a thread whose turn still runs waits for that turn to end. Steering the running turn could break the work in progress, so `dispatch` does that only when the user asks.
