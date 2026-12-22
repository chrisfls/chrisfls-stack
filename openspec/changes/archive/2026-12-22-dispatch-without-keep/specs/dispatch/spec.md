## REMOVED Requirements

### Requirement: Archive the dispatching thread

Replaced by "Archive the dispatching thread only when it holds no other work", because the `--keep` option that its scenario named is gone.

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Send to a thread the request names

When the target is a thread's link or ID, such as a child or subagent of the dispatching thread, the agent SHALL send the command to that thread without searching for other threads or asking which one.

#### Scenario: The request names a child by its ID

- GIVEN the orchestrating thread has a child with the ID `thread:delegated-task:abc`
- WHEN it runs `dispatch` with that ID and an answer to the child's question
- THEN the agent sends the answer to that child without searching for other threads, and leaves its own thread open, because it leads the child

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
- WHEN the user runs `dispatch` for that subject in a thread that holds no other work
- THEN the agent sends nothing, says that no thread matched, starts a thread with the command as its brief without asking, and says in its reply that it started one

#### Scenario: No thread matches in a thread that holds other work

- GIVEN no thread works on the subject "currency rounding", and the thread that runs `dispatch` leads child threads that are still running
- WHEN the agent runs `dispatch` for that subject
- THEN the agent sends nothing, says that no thread matched, starts no thread, and leaves the start to its own work, which starts one child

### Requirement: Orchestrate messages other threads through dispatch

The `orchestrate` skill SHALL send every message to another thread, such as a task, an answer to a child's question, follow-up work or another child's result, with `dispatch`, naming the child's link or ID when it has one. Before it starts a child for a task on an issue, a pull request or a subject, it SHALL run `dispatch` with the brief, and SHALL start a child only when no thread works on it, or when the user picks a new thread.

#### Scenario: A child asks a question

- GIVEN a child of the orchestrating thread ended its run with a question
- WHEN the agent answers it
- THEN it sends the answer to that child with `dispatch` and the child's ID, and its own thread stays open

#### Scenario: A thread already works on the pull request

- GIVEN the user asks the orchestrating thread to get pull request 42 rebased, and another thread is linked to pull request 42
- WHEN the agent hands out the task
- THEN it sends the brief to that thread with `dispatch`, instead of starting a child, and its own thread stays open
