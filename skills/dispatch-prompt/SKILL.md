---
name: dispatch-prompt
description: Use when the user asks to send a prompt to the thread that works on an issue, a pull request or a subject, or to a new thread when none does.
disable-model-invocation: true
---

# Dispatch prompt

Send a prompt to another thread: the one the request names, the one already working on an issue, a pull request or a subject, or a new one. Then archive this thread when it holds no other work (step 7).

The request names the target, such as `#95`, a pull request's link, a few words of a subject, or a thread's link or ID, and the prompt. It has no option for the archive: step 7 decides it.

1. Find the threads that could match, as "Find earlier sessions on a ticket or branch" in [[skill:harnesses]] says.
   - When the target is a thread's link or ID, such as a child or subagent of this thread, skip the search and send to that thread, as step 5 says.
   - For an issue or a pull request, match its number and repository against each thread's linked issues and pull requests, branch, title and messages. A thread linked to it, or on its branch, matches better than one that only mentions it.
   - For a subject, match thread titles first, then recent messages.
   - Leave out this thread, archived threads and subagents.
2. When one thread matches better than the others, send to it without asking.
3. When several threads match and none is clearly the one, send nothing yet. Ask the user whether to send the prompt to the closest of them or to a new thread.
   - Give the closest one's link, title, last activity and why it is closest, and list the others the same way.
4. When no thread matches, send nothing and say so. When this thread holds no other work (step 7), start a thread at once with the prompt as its brief, as "Start a thread for a ticket" says, without asking, and say in your reply that you started it. When this thread holds other work, leave the start to that work, so that the task gets one thread.
5. Send the prompt to the thread found or picked, as the entry "Hand work to another thread" in your harness's file of [[skill:harnesses]] says, with what [[skill:trust-but-verify]] says a sent task carries.
   - When the user picks a new thread, start it with the prompt as its brief, as "Start a thread for a ticket" says. When this thread holds other work, leave the start to that work, and report the pick in one line.
   - Send the prompt as written. Add only what it needs to stand on its own in that thread, such as which pull request "rebase it" means.
   - Where the harness lets you choose, queue it after the running turn, unless the user asks to steer or interrupt.
6. Reply in one line, with the target thread's link.
7. Archive this thread as "Archive this thread" in [[skill:harnesses]] says, as the last step of the turn, only once the prompt has reached a thread and this thread holds no other work. Otherwise leave it open, including while the user answers, and when the send failed.
   - Other work is anything in this thread besides the prompt: a task it is in the middle of, child threads it leads or waits on, or a question it asked the user that is still open.
   - When you cannot tell whether it holds other work, leave it open.
