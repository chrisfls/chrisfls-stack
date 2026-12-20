## Purpose

How an agent runs a command in the thread that already works on an issue, a pull request or a subject, and what happens to its own thread afterwards. The rules hold in every harness.

## ADDED Requirements

### Requirement: Find the thread that works on the target

The `dispatch` skill SHALL find the thread that works on the issue, pull request or subject that the request names, with the tools that `harnesses` gives for finding earlier sessions, which every harness has. It MUST prefer a thread linked to the issue or pull request, or on its branch, over one that only mentions it, and MUST leave out its own thread, archived threads and subagents. When one thread matches better than the others, the agent SHALL send to it without asking.

#### Scenario: One thread is linked to the pull request

- GIVEN a thread is linked to pull request 42, and another thread only mentions it in a message
- WHEN the user runs `dispatch` for pull request 42
- THEN the agent sends the command to the linked thread without asking

### Requirement: Ask the user when the target is unclear

When several threads match and none is clearly the one, the agent MUST NOT send the command yet. It SHALL ask the user whether to send it to the closest of them, named with its link and why it is the closest, or to a new thread, and SHALL list the others so that the user can pick one of them instead.

#### Scenario: Two threads work on the same issue

- GIVEN two threads are both on the branch of issue 50
- WHEN the user runs `dispatch` for issue 50
- THEN the agent sends nothing yet, and asks whether to send the command to the closest thread, which it names with its link, or to a new thread

### Requirement: Start a new thread when the user picks one

When the user picks a new thread, the agent SHALL start it with the command as its brief, as `harnesses` says. Under `--keep`, it SHALL leave that to the caller.

#### Scenario: The user picks a new thread

- GIVEN the agent asked whether to send to the closest thread or a new one, without `--keep`
- WHEN the user picks a new thread
- THEN the agent starts one with the command as its brief, and archives its own thread once the command has reached it

### Requirement: Say so when no thread matches

When no thread matches, the agent SHALL send nothing and say so, and, without `--keep`, SHALL offer to start a thread for the command.

#### Scenario: No thread works on the subject

- GIVEN no thread works on the subject "currency rounding"
- WHEN the user runs `dispatch` for that subject without `--keep`
- THEN the agent sends nothing, says that no thread matched, and offers to start one

### Requirement: Send the command as a new turn

The agent SHALL send the user's command as written, adding only what it needs to stand on its own in the target thread, with what `trust-but-verify` says a sent task carries. Where the harness offers the choice, it MUST queue the command after the thread's running turn, and MUST NOT steer or interrupt that turn unless the user asks.

#### Scenario: The target thread is busy

- GIVEN the thread linked to pull request 42 is in the middle of a turn
- WHEN the user runs `dispatch` for pull request 42 with "rebase it onto main"
- THEN the agent queues the command, quoting the user's request and naming its own thread, without steering the running turn

### Requirement: Archive the dispatching thread

After a successful send, and unless the request passes `--keep`, the agent SHALL archive its own thread as the last step of its turn, as `harnesses` says for its harness, or end the turn where the harness cannot archive a thread. It MUST NOT archive its thread before the command has reached a thread, such as while the user answers or starts a thread the harness cannot start, or when the send failed.

#### Scenario: The send succeeded

- GIVEN the agent sent the command to the thread linked to pull request 42
- WHEN it finishes the turn
- THEN it replies in one line with the target thread's link, and archives its own thread

#### Scenario: The request passes --keep

- GIVEN the user runs `dispatch` for pull request 42 with `--keep`
- WHEN the send succeeds
- THEN the agent replies with the target thread's link and leaves its own thread as it is

### Requirement: Orchestrate reuses the thread that holds the work

The `orchestrate` skill SHALL run `dispatch` with `--keep` before it starts a child for a task on an issue, a pull request or a subject, and SHALL start a child when no thread works on it, or when the user picks a new thread.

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

### Requirement: Dispatch works in every harness

Every harness file of `harnesses` SHALL give a way to find earlier threads, to send a thread a brief, to start a thread, and to archive this one, or a fallback that asks the user. Where a thread cannot receive a message, such as a Claude Code session that is not running, the entry SHALL tell the agent to give the user the command that opens that thread and the brief to send there.

#### Scenario: The Claude Code session is not running

- GIVEN the agent runs in Claude Code on its own, and the only session on pull request 42 is not running
- WHEN `dispatch` reaches its send step
- THEN the agent gives the user `claude --resume` with that session's ID and the command to send, and leaves its own thread open
