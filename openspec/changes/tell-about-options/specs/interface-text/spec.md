## ADDED Requirements

### Requirement: Users can find what was added

The `no-gold-plating` skill SHALL have an agent that adds a feature tell its users about it where they would look for it, such as `--help`, the README or the page itself.

#### Scenario: A keyboard shortcut

- GIVEN a request for a dark theme that people switch with a key
- WHEN the agent changes the page
- THEN the page shows its visitors the key or a control that switches the theme
