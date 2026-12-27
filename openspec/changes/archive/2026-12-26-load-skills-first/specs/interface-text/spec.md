## MODIFIED Requirements

### Requirement: Agents that write code reach the rules

The `no-gold-plating` skill SHALL have an agent whose change adds any text that a program shows its users, such as a button, a tooltip, a status line or help, read `references/interface-text.md` of `know-your-audience` as soon as it has read the skill, before the code.

#### Scenario: Help written as strings in code

- GIVEN a request to add a tooltip and a help section to a page
- WHEN the agent has read `no-gold-plating`
- THEN it reads `references/interface-text.md` of `know-your-audience` before the page's code

#### Scenario: A panel inside another program

- GIVEN a page that opens as a side panel in the spreadsheet program its users work in all day
- WHEN the agent adds a status line for unsaved changes and a help section
- THEN neither tells the users to save the workbook
