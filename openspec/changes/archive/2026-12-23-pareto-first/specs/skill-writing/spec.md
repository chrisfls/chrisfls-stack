## ADDED Requirements

### Requirement: A skill teaches concepts

The `writing-skills` repository skill SHALL have the agent write a skill that teaches the concept and leaves how to use it, and in what order, to the agent that reads it. It SHALL allow steps only where `references/skill-content.md` says to keep them, such as where their order prevents harm that no later step undoes.

#### Scenario: A skill on reviewing migrations

- GIVEN a request for a skill on what to look for when reviewing database migrations
- WHEN the agent drafts its body
- THEN the body says what makes a migration risky and why
- AND it holds no numbered steps
