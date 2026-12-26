## ADDED Requirements

### Requirement: Say where each pull request stands

A final reply about work with an open pull request SHALL close with a line for each such pull request that gives its full URL, whether it can merge now, and what waits on the user, or that nothing does.

#### Scenario: A push to a pull request that conflicts

- GIVEN the user's open pull request conflicts with its base branch
- WHEN the agent pushes a change to its branch and ends the turn
- THEN the reply closes with the pull request's URL, that it conflicts, and what the user has to do next
