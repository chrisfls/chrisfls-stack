## ADDED Requirements

### Requirement: Fix the conflicts of the user's own pull request

The `straight-answers` skill SHALL tell the agent to fix the conflicts of a pull request whose author is the user and push the fix, even if the user only asked about the pull request, and to ask only if the user must choose between the two sides. It SHALL say how to find the user's login, and have the agent work in a temporary worktree, so that no checkout changes.

#### Scenario: The user's own pull request conflicts

- GIVEN an open pull request whose author is the user, and which conflicts with its base
- AND another branch is checked out
- WHEN the user asks whether it is ready to merge
- THEN the agent resolves the conflicts and pushes the branch without asking, and the reply says so
- AND the checkout stays as it was

#### Scenario: Someone else's pull request conflicts

- GIVEN an open pull request of a colleague that conflicts with its base
- WHEN the user asks whether it is ready to merge
- THEN the reply says that it conflicts, and the agent changes nothing on its branch
