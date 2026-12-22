## ADDED Requirements

### Requirement: Ask for a missing prompt before searching

When the request names a target and no prompt, the agent SHALL ask the user for the prompt, and MUST NOT search for threads before the answer.

#### Scenario: Two issue links and nothing else

- GIVEN the user runs `dispatch-prompt` with the links of two issues and no prompt
- WHEN the agent reads the request
- THEN it asks what to send, and searches for no thread yet

### Requirement: The T3 Code file says what a settled thread is

The T3 Code file of `harnesses` SHALL say what a settled thread is, and which tools show that a thread is settled.

#### Scenario: The search returns a settled thread

- GIVEN `t3_thread_search` returns a thread without saying whether it is settled
- WHEN the agent looks up in `harnesses` how to find earlier sessions
- THEN it learns that `t3_thread_read` and `t3_thread_list` show `settled`

## MODIFIED Requirements

### Requirement: Find the thread that works on the target

The `dispatch-prompt` skill SHALL find the thread that works on the issue, pull request or subject that the request names, with the tools that `harnesses` gives for finding earlier sessions, which every harness has. It MUST prefer a thread linked to the issue or pull request, or on its branch, over one that only mentions it. It MUST leave out its own thread, archived threads, subagents and, unless the user names one, settled threads. When one thread matches better than the others, the agent SHALL send to it without asking.

#### Scenario: One thread is linked to the pull request

- GIVEN a thread is linked to pull request 42, and another thread only mentions it in a message
- WHEN the user runs `dispatch-prompt` for pull request 42
- THEN the agent sends the prompt to the linked thread without asking

#### Scenario: The only thread on the issue is settled

- GIVEN the only thread linked to issue 50 is settled in T3 Code
- WHEN the user runs `dispatch-prompt` for issue 50 in a thread that holds no other work
- THEN the agent starts a new thread with the prompt as its brief, and sends nothing to the settled one

### Requirement: Start a new thread when the user picks one

When the user asks for a new thread, or turns the matches down, such as by saying that they are settled, the agent SHALL start a new thread at once with the prompt as its brief, as `harnesses` says, and MUST NOT ask again. When its own thread holds other work, it SHALL leave that start to the work, and say so in one line.

#### Scenario: The user picks a new thread

- GIVEN the agent asked whether to send to the closest thread or a new one, in a thread that holds no other work
- WHEN the user picks a new thread
- THEN the agent starts one with the prompt as its brief, and archives its own thread once the prompt has reached it

#### Scenario: The user says the matches are settled

- GIVEN the agent asked which of two threads on issue 50 to send to, in a thread that holds no other work
- WHEN the user answers that both are settled
- THEN the agent starts a new thread with the prompt as its brief, without another question
