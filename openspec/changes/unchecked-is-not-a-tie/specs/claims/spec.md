## ADDED Requirements

### Requirement: An unchecked point is open, not a tie

In a comparison, the `straight-answers` skill SHALL have the agent present a point that it did not check as open, never as a tie between the options. It SHALL have the agent look up what could set the options apart on that point before it replies, and say for each option what it found.

#### Scenario: Consoles were tested in no language

- GIVEN notes on three languages that say only "not tested in any language" for consoles, and a user who may need consoles later
- WHEN the agent compares the languages
- THEN it looks up how each language fits consoles
- AND the reply says for each language what it found, and what is still unchecked
