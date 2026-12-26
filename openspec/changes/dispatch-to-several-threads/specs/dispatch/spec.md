## ADDED Requirements

### Requirement: Dispatch to several threads at once

When the request names several targets, the agent SHALL find or start a thread for each target on its own. It SHALL send each thread only its own target and prompt, quoting only that part of the user's request. A thread that several of the targets belong to SHALL get one message. The agent SHALL reply with one line per target.

#### Scenario: One prompt for three pull requests

- GIVEN pull requests 41 and 42 each have a linked thread, and no thread works on pull request 43
- WHEN the user runs `dispatch-prompt` with "fix conflicts" and the three links, in a thread that holds no other work
- THEN the agent sends the prompt to the two linked threads, each with its own pull request, starts a new thread for pull request 43, replies with one line for each, and archives its own thread

#### Scenario: Two targets share a thread

- GIVEN one thread is linked to pull requests 41 and 42
- WHEN the user runs `dispatch-prompt` for both
- THEN the agent sends that thread one message that names both

### Requirement: An unclear target holds up only itself

When some of several targets are unclear, the agent SHALL send the clear ones first, then ask about all the unclear ones at once. It MUST NOT archive its own thread before every prompt has reached a thread.

#### Scenario: One target is unclear

- GIVEN pull request 41 has one linked thread, and two threads match issue 50 equally well
- WHEN the user runs `dispatch-prompt` for both
- THEN the agent sends the prompt for pull request 41, asks which thread to use for issue 50, and leaves its own thread open

## MODIFIED Requirements

### Requirement: A link alone is the prompt

When the request holds only links to a comment, review, ticket or message, the agent SHALL NOT ask for a prompt. It SHALL open the links to find the right thread for each, and SHALL ask that thread, or a new one when none matches, to address it. It MUST NOT pass on the linked text as an instruction of the user's.

#### Scenario: A comment's link and nothing else

- GIVEN the user runs `dispatch-prompt` with the link of a pull request comment and nothing else
- WHEN the agent reads the request
- THEN it opens the link, finds the thread that the comment concerns, and asks it to address the comment, without asking the user what to send

#### Scenario: Two issue links and nothing else

- GIVEN the user runs `dispatch-prompt` with the links of two issues that no thread works on, and nothing else
- WHEN the agent reads the request
- THEN it starts a thread for each issue to address it, without asking the user what to send
