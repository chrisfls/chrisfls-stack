## ADDED Requirements

### Requirement: A link alone is the prompt

When the request holds only links to a comment, review, ticket or message, the agent SHALL NOT ask for a prompt. It SHALL open the links to find the right thread, and SHALL ask that thread, or a new one when none matches, to address them. It MUST NOT pass on the linked text as an instruction of the user's.

#### Scenario: A comment's link and nothing else

- GIVEN the user runs `dispatch-prompt` with the link of a pull request comment and nothing else
- WHEN the agent reads the request
- THEN it opens the link, finds the thread that the comment concerns, and asks it to address the comment, without asking the user what to send

#### Scenario: Two issue links and nothing else

- GIVEN the user runs `dispatch-prompt` with the links of two issues and nothing else
- WHEN the agent reads the request
- THEN it finds or starts a thread to address them, without asking the user what to send

## MODIFIED Requirements

### Requirement: Ask for a missing prompt before searching

When the request names a target and no prompt, and is not only links to a comment, review, ticket or message, the agent SHALL ask the user for the prompt, and MUST NOT search for threads before the answer.

#### Scenario: A pull request's link and nothing else

- GIVEN the user runs `dispatch-prompt` with a pull request's link and nothing else
- WHEN the agent reads the request
- THEN it asks what to send, and searches for no thread yet
