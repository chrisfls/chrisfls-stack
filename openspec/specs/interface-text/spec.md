# interface-text Specification

## Purpose

What the text that a program shows its users says, such as a label, a tooltip, a status line, an error or help, and how agents that write code come to follow it.

## Requirements

### Requirement: Say only what the program adds

The `know-your-audience` skill SHALL have the agent leave out of interface text what the people who use the program already know from any program, or from the program that it plugs into. A line that this leaves empty SHALL go. The text SHALL stay when its readers are beginners, or when the agent was asked for it.

#### Scenario: A plugin for an editor

- GIVEN a plugin for a map editor, whose users save their project in that editor every day
- WHEN the agent writes the plugin's help and its status line
- THEN neither tells the users to save, or that the game changes once they save
- AND the help says what a save does that is the plugin's own, such as marking the blocked cells

#### Scenario: Beginners

- GIVEN a getting-started page for people who have never used the editor
- WHEN the agent writes or corrects it
- THEN it may say how to save, and that the game changes once they save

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

### Requirement: Users can find what was added

The `no-gold-plating` skill SHALL have an agent that adds a feature tell its users about it where they would look for it, such as `--help`, the README or the page itself.

#### Scenario: A keyboard shortcut

- GIVEN a request for a dark theme that people switch with a key
- WHEN the agent changes the page
- THEN the page shows its visitors the key or a control that switches the theme
