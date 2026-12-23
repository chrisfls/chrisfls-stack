## ADDED Requirements

### Requirement: Title and body stay true in users' projects

After a push to a branch with an open pull request, in any repository, the `keep-work-pushed` skill SHALL have the agent reread the pull request's title and body, and correct in the same turn what the push made untrue. When the pull request's author is not the user, the agent SHALL leave the text as it is and tell the user what is untrue.

#### Scenario: A push replaces what the body describes

- GIVEN the user's open pull request, whose body says that a due date on a weekend moves to Monday
- WHEN the agent pushes a commit that moves the date back to Friday instead
- THEN it corrects the body in the same turn

#### Scenario: Someone else's pull request

- GIVEN an open pull request that a colleague of the user opened
- WHEN the agent pushes a commit that makes its body untrue
- THEN it does not edit the body
- AND it tells the user which statement is untrue now
