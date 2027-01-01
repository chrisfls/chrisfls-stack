---
name: orchestrate
description: Use when leading work that child threads or agents do from this thread.
disable-model-invocation: true
---

# Orchestrate

Lead from this thread: keep the decisions and the user's conversation here, and hand the work to child agents. Send every message to another thread with [[skill:dispatch-prompt]], such as a task, an answer, follow-up work or another child's result, with the child's link or ID when there is one. Do every other step with your harness's tools, under "Lead child threads" in [[skill:harnesses]], and add nothing to what the harness does natively.

1. Split the work into tasks that a child can finish alone, and size each child with `chrisfls-stack:right-size-agents`.
2. Brief each child so the brief stands alone: the goal, its scope, what is already ruled out, the files to read, what done means, and how to reach this thread. Tell it to report back when it is done, blocked or has a question, and to ask instead of guessing.
   - Never brief a child to wait out a block, such as a blank screen. Have it take a safe way around at once, or else report the block with the ways it found.
   - Write out each limit the user set that a workaround could break, with the shortcuts it rules out, such as "PostgreSQL only, so no SQLite in the tests either".
   - For a task on an issue, a pull request or a subject, run [[skill:dispatch-prompt]] with the brief before starting a child, so that a thread that already works on it gets the task. Start a child when no thread does, or when the user picks a new thread.
3. While children work, do the work that does not depend on them, or end the turn. Never poll: the harness tells this thread when a child reports.
4. Answer a child's question or blocker with a message. Send follow-up work to the child that holds its context, instead of starting a new one.
   - When an agent declines any of a task, don't stop or wait for the user: read `references/when-an-agent-declines.md`, and ask it other questions about the work at once.
5. Check each result against its brief before trusting it: read the diff, files or output it names. A child that went quiet may be waiting for input, not done.
   - Before you tell the user how a running child is doing, read its latest messages, not only its status or files.
   - Brief a reviewer of a result as follows:
     - Give it a goal opposed to the author's, such as finding what the change breaks, not confirming that it works.
     - Have it run the change, not only read the diff.
     - Prefer a reviewer from a different model family than the author's, if the user has access to one, because they catch different problems.
       - If your harness can't start one, an installed agent tool may. Use it when the user's own rules or skills explicitly allow it. Otherwise ask the user first, or, while [[skill:autonomous-mode]] is on, postpone it as a step that needs approval.
6. Pass one child's result to another yourself, so every exchange goes through this thread.
7. Stop each child no longer needed.
8. Tell the user what matters from the results, and name each child by its link or name.
