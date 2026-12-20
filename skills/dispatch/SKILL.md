---
name: dispatch
description: Use when the user asks to send a command to the thread that works on an issue, a pull request or a subject.
disable-model-invocation: true
---

# Dispatch

Run a command in the thread that already works on an issue, a pull request or a subject, where its context is. Then archive this thread, which only passed the command on.

The request names the target, such as `#95`, a pull request's link or a few words of a subject, and the command. With `--keep`, this thread stays as it is after the send. [[skill:orchestrate]] passes `--keep`, because its thread has more work.

1. Find the thread with the tools for "Hand work to another thread" in [[skill:harnesses]].
   - For an issue or a pull request, match its number and repository against each thread's linked issues and pull requests, branch, title and messages. Prefer a thread linked to it, or on its branch, over one that only mentions it.
   - For a subject, match thread titles first, then recent messages.
   - Leave out this thread, archived threads and subagents.
2. When several threads could match, send nothing. List each with its link, title and last activity, and ask the user which one.
3. When no thread matches, send nothing, and say so. Without `--keep`, offer to start a thread for it, as "Start a thread for a ticket" in [[skill:harnesses]] says.
4. Send the command to the thread, as "Hand work to another thread" says, with what [[skill:trust-but-verify]] says a sent task carries.
   - Send the command as written. Add only what it needs to stand on its own in that thread, such as which pull request "rebase it" means.
   - Queue it after the thread's running turn. Steer or interrupt that turn only when the user asks.
5. Reply in one line, with the target thread's link.
6. Unless the request passes `--keep`, archive this thread as "Archive this thread" in [[skill:harnesses]] says, as the last step of the turn. Leave it open when a step above stopped or the send failed, so that the user sees why.
