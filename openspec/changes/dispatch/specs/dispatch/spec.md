## Purpose

How an agent runs a command in the thread that already works on an issue, a pull request or a subject, and what happens to its own thread afterwards. The rules hold in every harness.

## ADDED Requirements

### Requirement: Find the thread that works on the target

The `dispatch` skill SHALL find the thread that works on the issue, pull request or subject that the request names, with the tools that `harnesses` gives for handing work to another thread. It MUST prefer a thread linked to the issue or pull request, or on its branch, over one that only mentions it, and MUST leave out its own thread, archived threads and subagents.

#### Scenario: One thread is linked to the pull request

- GIVEN a thread is linked to pull request 42, and another thread only mentions it in a message
- WHEN the user runs `dispatch` for pull request 42
- THEN the agent picks the linked thread

### Requirement: Send nothing when the target is unclear

When no thread matches, or several could, the agent MUST NOT send the command. When several could, it SHALL list each with its link and ask the user which one. When none does, it SHALL say so, and, without `--keep`, offer to start a thread for it.

#### Scenario: Two threads work on the same issue

- GIVEN two threads are both linked to issue 50
- WHEN the user runs `dispatch` for issue 50
- THEN the agent sends nothing, lists both threads with their links, and asks which one to use

### Requirement: Send the command as a new turn

The agent SHALL send the user's command as written, adding only what it needs to stand on its own in the target thread, with what `trust-but-verify` says a sent task carries. It MUST queue the command after the thread's running turn, and MUST NOT steer or interrupt that turn unless the user asks.

#### Scenario: The target thread is busy

- GIVEN the thread linked to pull request 42 is in the middle of a turn
- WHEN the user runs `dispatch` for pull request 42 with "rebase it onto main"
- THEN the agent queues the command, quoting the user's request and naming its own thread, without steering the running turn

### Requirement: Archive the dispatching thread

After a successful send, and unless the request passes `--keep`, the agent SHALL archive its own thread as the last step of its turn, as `harnesses` says for its harness, or end the turn where the harness cannot archive a thread. It MUST NOT archive its thread when the send did not happen or failed.

#### Scenario: The send succeeded

- GIVEN the agent sent the command to the thread linked to pull request 42
- WHEN it finishes the turn
- THEN it replies in one line with the target thread's link, and archives its own thread

#### Scenario: The request passes --keep

- GIVEN the user runs `dispatch` for pull request 42 with `--keep`
- WHEN the send succeeds
- THEN the agent replies with the target thread's link and leaves its own thread as it is

### Requirement: Orchestrate reuses the thread that holds the work

The `orchestrate` skill SHALL run `dispatch` with `--keep` before it starts a child for a task on an issue, a pull request or a subject, and SHALL start a child only when no thread works on it.

#### Scenario: A thread already works on the pull request

- GIVEN the user asks the orchestrating thread to get pull request 42 rebased, and another thread is linked to pull request 42
- WHEN the agent hands out the task
- THEN it sends the brief to that thread with `dispatch` and `--keep`, instead of starting a child, and its own thread stays open

### Requirement: Every harness says how to archive a thread

The `harnesses` skill SHALL list "Archive this thread" among its operations, and every harness file SHALL have an entry for it, with a fallback where the harness has no way to archive a thread.

#### Scenario: Claude Code on its own

- GIVEN the agent runs in Claude Code on its own
- WHEN `dispatch` reaches its archive step
- THEN the entry for Claude Code tells it to end the turn
