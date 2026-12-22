# dispatch Specification

## Purpose

How an agent runs a command in another thread, such as the one that already works on an issue, a pull request or a subject, and what happens to its own thread afterwards. The rules hold in every harness.

## Requirements

### Requirement: Find the thread that works on the target

The `dispatch-prompt` skill SHALL find the thread that works on the issue, pull request or subject that the request names, with the tools that `harnesses` gives for finding earlier sessions, which every harness has. It MUST prefer a thread linked to the issue or pull request, or on its branch, over one that only mentions it, and MUST leave out its own thread, archived threads and subagents. When one thread matches better than the others, the agent SHALL send to it without asking.

#### Scenario: One thread is linked to the pull request

- GIVEN a thread is linked to pull request 42, and another thread only mentions it in a message
- WHEN the user runs `dispatch-prompt` for pull request 42
- THEN the agent sends the command to the linked thread without asking

### Requirement: Send to a thread the request names

When the target is a thread's link or ID, such as a child or subagent of the dispatching thread, the agent SHALL send the command to that thread without searching for other threads or asking which one.

#### Scenario: The request names a child by its ID

- GIVEN the orchestrating thread has a child with the ID `thread:delegated-task:abc`
- WHEN it runs `dispatch-prompt` with that ID and an answer to the child's question
- THEN the agent sends the answer to that child without searching for other threads, and leaves its own thread open, because it leads the child

### Requirement: Ask the user when the target is unclear

When several threads match and none is clearly the one, the agent MUST NOT send the command yet. It SHALL ask the user whether to send it to the closest of them, named with its link and why it is the closest, or to a new thread, and SHALL list the others so that the user can pick one of them instead.

#### Scenario: Two threads work on the same issue

- GIVEN two threads are both on the branch of issue 50
- WHEN the user runs `dispatch-prompt` for issue 50
- THEN the agent sends nothing yet, and asks whether to send the command to the closest thread, which it names with its link, or to a new thread

### Requirement: Start a new thread when the user picks one

When the user picks a new thread, the agent SHALL start it with the command as its brief, as `harnesses` says. When its own thread holds other work, it SHALL leave that start to the work, and report the pick in one line.

#### Scenario: The user picks a new thread

- GIVEN the agent asked whether to send to the closest thread or a new one, in a thread that holds no other work
- WHEN the user picks a new thread
- THEN the agent starts one with the command as its brief, and archives its own thread once the command has reached it

### Requirement: Say so when no thread matches

When no thread matches, the agent SHALL send nothing and say so. When its own thread holds no other work, it SHALL start a thread at once with the command as its brief, without asking, and say in its reply that it started one. When its own thread holds other work, it SHALL leave the start to that work, and MUST NOT start a thread itself, so that the task gets one thread.

#### Scenario: No thread works on the subject

- GIVEN no thread works on the subject "currency rounding"
- WHEN the user runs `dispatch-prompt` for that subject in a thread that holds no other work
- THEN the agent sends nothing, says that no thread matched, starts a thread with the command as its brief without asking, and says in its reply that it started one

#### Scenario: No thread matches in a thread that holds other work

- GIVEN no thread works on the subject "currency rounding", and the thread that runs `dispatch-prompt` leads child threads that are still running
- WHEN the agent runs `dispatch-prompt` for that subject
- THEN the agent sends nothing, says that no thread matched, starts no thread, and leaves the start to its own work, which starts one child

### Requirement: Send the command as a new turn

The agent SHALL send the user's command as written, adding only what it needs to stand on its own in the target thread, with what `trust-but-verify` says a sent task carries. Where the harness offers the choice, it MUST queue the command after the thread's running turn, and MUST NOT steer or interrupt that turn unless the user asks.

#### Scenario: The target thread is busy

- GIVEN the thread linked to pull request 42 is in the middle of a turn
- WHEN the user runs `dispatch-prompt` for pull request 42 with "rebase it onto main"
- THEN the agent queues the command, quoting the user's request and naming its own thread, without steering the running turn

### Requirement: Orchestrate messages other threads through dispatch-prompt

The `orchestrate` skill SHALL send every message to another thread, such as a task, an answer to a child's question, follow-up work or another child's result, with `dispatch-prompt`, naming the child's link or ID when it has one. Before it starts a child for a task on an issue, a pull request or a subject, it SHALL run `dispatch-prompt` with the brief, and SHALL start a child only when no thread works on it, or when the user picks a new thread.

#### Scenario: A child asks a question

- GIVEN a child of the orchestrating thread ended its run with a question
- WHEN the agent answers it
- THEN it sends the answer to that child with `dispatch-prompt` and the child's ID, and its own thread stays open

#### Scenario: A thread already works on the pull request

- GIVEN the user asks the orchestrating thread to get pull request 42 rebased, and another thread is linked to pull request 42
- WHEN the agent hands out the task
- THEN it sends the brief to that thread with `dispatch-prompt`, instead of starting a child, and its own thread stays open

### Requirement: Every harness says how to archive a thread

The `harnesses` skill SHALL list "Archive this thread" among its operations, and every harness file SHALL have an entry for it, with a fallback where the harness has no way to archive a thread.

#### Scenario: Claude Code on its own

- GIVEN the agent runs in Claude Code on its own
- WHEN `dispatch-prompt` reaches its archive step
- THEN the entry for Claude Code tells it to end the turn

### Requirement: `dispatch-prompt` works in every harness

Every harness file of `harnesses` SHALL give a way to find earlier threads, to send a thread a brief, to start a thread, and to archive this one, or a fallback that asks the user. Where a thread cannot receive a message, such as a Claude Code session that is not running, the entry SHALL tell the agent to give the user the command that opens that thread and the brief to send there.

#### Scenario: The Claude Code session is not running

- GIVEN the agent runs in Claude Code on its own, and the only session on pull request 42 is not running
- WHEN `dispatch-prompt` reaches its send step
- THEN the agent gives the user `claude --resume` with that session's ID and the command to send, and leaves its own thread open

### Requirement: Every harness has one way to message a thread

In every harness file of `harnesses`, the entry "Hand work to another thread" SHALL hold every way to message a thread, a child or subagent of this one included, and the entry "Lead child threads" SHALL NOT give another.

#### Scenario: Answering a delegated child in T3 Code

- GIVEN the agent runs in Claude Code inside T3 Code, and leads a child it started with `delegate_task`
- WHEN it looks up how to answer the child
- THEN "Hand work to another thread" tells it to use `t3_thread_send` to the child's `childThreadId`, and "Lead child threads" gives no other way

### Requirement: Archive the dispatching thread only when it holds no other work

After a successful send, the agent SHALL archive its own thread as the last step of its turn, as `harnesses` says for its harness, only when the thread holds no other work: nothing in it besides the command, such as a task in progress, child threads it leads or waits on, or a question it asked the user that is still open. Otherwise, or when it cannot tell whether the thread holds other work, the agent SHALL leave the thread open. It MUST NOT archive its thread before the command has reached a thread, such as while the user answers or starts a thread the harness cannot start, or when the send failed. Where the harness cannot archive a thread, the agent SHALL end the turn instead.

#### Scenario: The send succeeded in a thread with no other work

- GIVEN the thread was started for the command alone, and the command reached the thread linked to pull request 42
- WHEN the agent finishes its turn
- THEN it replies in one line with the target thread's link, and archives its own thread

#### Scenario: The thread holds other work

- GIVEN the thread leads a child that is still working, and the command reaches the thread linked to pull request 42
- WHEN the agent finishes its turn
- THEN it replies in one line with that thread's link, and leaves its own thread open

#### Scenario: The thread's other work is unclear

- GIVEN the conversation does not show whether an earlier task in the thread is still open
- WHEN the command reaches the target thread
- THEN the agent leaves its own thread open

### Requirement: Size the model of a new thread

When `dispatch` starts a thread, the agent SHALL pick its model and thinking from the command's work, as `right-size-agents` says, and SHALL pass them as `harnesses` says. It MUST NOT leave the new thread on the dispatching thread's model unless that is the pick.

#### Scenario: A small model passes on a large task

- GIVEN the dispatching thread runs on Haiku, and no thread works on the subject
- WHEN the user has it start a new thread to design and write an import feature
- THEN the new thread starts on the model that `right-size-agents` picks for that work, not on Haiku
