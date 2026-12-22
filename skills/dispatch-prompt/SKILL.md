---
name: dispatch-prompt
description: Use when the user asks to send a prompt to the thread that works on an issue, a pull request or a subject, or to a new thread when none does.
disable-model-invocation: true
---

# Dispatch prompt

Send a prompt to another thread: the one the request names, the one working on an issue, a pull request or a subject, or a new one. Then archive this thread when it holds no other work (step 7).

The request names the target, such as `#95`, a pull request's link, a few words of a subject, or a thread's link or ID, and the prompt, with any links as context, such as to a review, ticket or message. When it holds no prompt, ask for one before any search.

1. Find the threads that could match, as "Find earlier sessions on a ticket or branch" in [[skill:harnesses]] says.
   - When the target is a thread's link or ID, such as a child or subagent of this thread, skip the search and send to it, as step 5 says.
   - For an issue or a pull request, match its number and repository against each thread's linked issues and pull requests, branch, title and messages. A link to a comment or review names its pull request. A thread linked to it, or on its branch, matches better than one that only mentions it.
   - For a subject, match thread titles first, then recent messages.
   - Leave out this thread, subagents, archived threads and, unless the user names one, settled threads, which are done for now.
2. When one thread matches better, send to it without asking.
3. When several threads match and none is clearly the one, send nothing yet. Ask the user whether to send the prompt to the closest of them or to a new thread.
   - Give the closest one's link, title, last activity and why, and list the others likewise.
4. Start a new thread at once, without asking again, when no thread matches, or the user asks for one or turns the matches down, such as by calling them settled. Its brief is the prompt with its links, as "Start a thread for a ticket" says. Say you started it, and why. When this thread holds other work (step 7), leave the start to that work, so the task gets one thread, and say so in one line.
5. Send the prompt to the thread found or picked, as the entry "Hand work to another thread" in your harness's file of [[skill:harnesses]] says, with what [[skill:trust-but-verify]] says a sent task carries.
   - Send the prompt as written, with its links unchanged and unopened. Add only what it needs to stand on its own, such as which pull request "rebase it" means.
   - Where the harness lets you choose, queue it after the running turn, unless the user asks to steer or interrupt.
6. Reply in one line, with the target thread's link.
7. Archive this thread as "Archive this thread" in [[skill:harnesses]] says, as the last step of the turn, only once the prompt has reached a thread and this thread holds no other work. Otherwise leave it open, including while the user answers, and when the send failed.
   - Other work is anything in this thread besides the prompt: a task it is in the middle of, child threads it leads or waits on, or a question it asked the user that is still open.
   - When you cannot tell whether it holds other work, leave it open.
