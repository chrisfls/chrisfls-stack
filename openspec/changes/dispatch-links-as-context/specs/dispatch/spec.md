## ADDED Requirements

### Requirement: Find the target from a comment or review link

The `dispatch-prompt` skill SHALL treat a link in the request to a comment or review of a pull request as naming that pull request, and SHALL find the thread for it the same way as for the pull request's number. When one thread matches better than the others, the agent SHALL send to it without asking.

#### Scenario: A review comment link names the pull request

- GIVEN a thread is linked to pull request 42, and the request gives a link to a review comment on pull request 42, with the prompt
- WHEN the user runs `dispatch-prompt` with that link and the prompt
- THEN the agent sends the prompt to the linked thread without asking, and passes the link on with it

### Requirement: Pass the request's links on to the target

The `dispatch-prompt` skill SHALL send each link that the request gives, unchanged, with the prompt, to the thread it sends to or starts, so that the thread can open the comment, ticket, review or message. It MUST NOT open the links itself. A brief that starts a new thread SHALL carry the links the same way.

#### Scenario: A ticket and a review comment come as context

- GIVEN the request gives a link to a review comment and a link to a ticket, with the prompt, and a thread is linked to the pull request of the comment
- WHEN the user runs `dispatch-prompt` with them
- THEN the agent sends the prompt to that thread with both links unchanged, and does not open either link

#### Scenario: No thread matches and the request has a link

- GIVEN no thread works on the subject of the request, the request gives a link to a message, and this thread holds no other work
- WHEN the user runs `dispatch-prompt` with the link and the prompt
- THEN the agent starts a thread at once with the prompt and the link in its brief, and says that it started one
