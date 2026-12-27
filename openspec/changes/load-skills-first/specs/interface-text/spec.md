## MODIFIED Requirements

### Requirement: Agents that write code reach the rules

The `no-gold-plating` skill SHALL have an agent read `references/interface-text.md` of `know-your-audience`, before the code, when the change adds text that a program shows its users, such as a label, a tooltip, a status line or help.

#### Scenario: Help written as strings in code

- GIVEN a request to add a tooltip and a help section to a page
- WHEN the agent writes it
- THEN it reads `references/interface-text.md` of `know-your-audience` first
