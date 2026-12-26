---
name: dispatch-prompt
description: Use when the user asks to send a prompt to the thread that works on an issue, a pull request or a subject, or to a new thread when none does.
disable-model-invocation: true
---

# Dispatch prompt

Send a prompt to the thread that the request names or that already works on its target, or to a new one.

The request names the target, such as `#95`, a pull request's link, a few words of a subject, or a thread's link or ID, and the prompt. A link alone to a comment, review, ticket or message is the prompt: open it to find the right thread, and ask that thread to address it. For any other target alone, ask for a prompt before any search.

For several targets, take steps 1 to 5 for each: one thread per target, new ones included. Quote to each thread only its own target's part of the request, so that it leaves the others alone. Targets that one thread already works on go in one message. Send the clear ones before you ask about all the unclear ones at once.

1. Find the threads that could match, as "Find earlier sessions on a ticket or branch" in [[skill:harnesses]] says.
   - When the target is a thread's link or ID, such as a child of this thread, skip the search.
   - For an issue or a pull request, match its number and repository against each thread's linked issues and pull requests, branch, title and messages. A thread linked to it, or on its branch, beats one that only mentions it.
   - For a subject, match titles first, then recent messages.
   - Leave out this thread, subagents, archived threads and, unless the user names one, settled threads, which are done for now.
2. When one thread matches better, send to it without asking.
3. When several match and none is clearly the one, send nothing for it yet. Ask the user whether to send to the closest or to a new thread.
   - Give the closest one's link, title, last activity and why, and list the others likewise.
4. Start a new thread at once, without asking, when no thread matches, or the user asks for one or turns the matches down, such as by calling them settled. Its brief is the prompt, as "Start a thread for a ticket" says. Say that you started it, and why. When this thread holds other work (step 7), leave the start to that work, and say so in one line.
5. Send the prompt to the thread found or picked, as "Hand work to another thread" in [[skill:harnesses]] says, with what [[skill:trust-but-verify]] says a sent task carries.
   - Send the prompt as written. Add only what it needs to stand on its own, such as which pull request "rebase it" means.
   - Where you can choose, queue it after the running turn, unless the user asks to steer or interrupt.
6. Reply in one line per target, with its thread's link.
7. Archive this thread as "Archive this thread" in [[skill:harnesses]] says, as the last step of the turn, only once every prompt has reached a thread and this thread holds no other work. Otherwise leave it open, including while the user answers, and when a send failed.
   - Other work is anything in this thread besides the prompt: a task in progress, child threads it leads or waits on, or an open question to the user.
   - When you cannot tell, leave it open.
