## ADDED Requirements

### Requirement: Title and body stay true after a push

After a push to an open pull request, the agent that pushed, or whose subagent pushed, SHALL reread the pull request's title and body, and correct in the same turn what the push made untrue.

#### Scenario: A review replaces the design

- GIVEN an open pull request whose title names a design
- WHEN the agent pushes a commit that replaces that design, as the review asked
- THEN it corrects the title and the body in the same turn

#### Scenario: A push changes nothing they say

- GIVEN an open pull request whose title and body are still true after a push
- WHEN the agent rereads them
- THEN it leaves them as they are
