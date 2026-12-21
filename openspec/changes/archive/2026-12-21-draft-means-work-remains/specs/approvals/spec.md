## ADDED Requirements

### Requirement: Draft only while work remains

The `ask-before-notifying` skill SHALL tell the agent to open a pull request as a draft, and to mark it ready without asking once only the user's review or decisions remain, even right after opening it, if the user owns the repository and the pull request has no other code owner, reviewer or commenter. Marking any other pull request ready SHALL still wait until the user asks.

#### Scenario: Only the user follows the repository

- GIVEN a draft pull request whose tests passed, in a repository the user owns, with no code owner, reviewer or commenter but the user
- WHEN only the user's review remains
- THEN the agent marks it ready without asking

#### Scenario: A decision waits on the user

- GIVEN a draft pull request whose tests passed, in a repository the user owns, with no code owner, reviewer or commenter but the user
- AND its body lists one decision for the user
- WHEN nothing else remains
- THEN the agent marks it ready, and the decision stays listed

#### Scenario: Someone else would be notified

- GIVEN a draft pull request whose work is done, in a repository where a colleague is a code owner
- WHEN only the user's review remains
- THEN the agent keeps it a draft, and asks the user before marking it ready
