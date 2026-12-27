## ADDED Requirements

### Requirement: Addressing an issue means fixing it

Asked to address or resolve issues, the agent SHALL open a pull request that fixes each one. It SHALL NOT close an issue unfixed without a strong reason, and a comment that advises closing it is not one.

#### Scenario: A comment advises closing

- GIVEN an open issue whose comment recommends closing it as not planned
- WHEN the user asks the agent to address the open issues
- THEN the agent fixes it in a pull request and leaves it open until then
