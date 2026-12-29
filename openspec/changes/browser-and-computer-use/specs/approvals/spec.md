## ADDED Requirements

### Requirement: No handover of a browser step before looking for a way

The `continue-if-safe` skill SHALL lead the agent to `browser-use` before it asks the user to take a step that needs their browser or sign-in.

#### Scenario: An expired login

- GIVEN a command that stopped because its login needs the user's browser
- WHEN the agent decides what to do next
- THEN it reads `browser-use`, and offers the way that skill gives
