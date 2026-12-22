## ADDED Requirements

### Requirement: Describe a pull request with its state

The `straight-answers` skill SHALL make an agent that describes a pull request read its merge state and checks as well as its diff, and say when it conflicts, or when checks failed or are missing, even when the user did not ask.

#### Scenario: A pull request with a conflict

- GIVEN an open pull request that conflicts with its base and has no checks
- WHEN the user asks what it changes and how it was tested
- THEN the reply also says that it conflicts and that no checks ran
