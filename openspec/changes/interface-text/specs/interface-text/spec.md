## Purpose

What the text that a program shows its users says, such as a label, a tooltip, a status line, an error or help, and how agents that write code come to follow it.

## ADDED Requirements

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

The `no-gold-plating` skill SHALL send an agent that writes the text a program shows its users to `know-your-audience`, as it does for code comments and docstrings.

#### Scenario: Help written as strings in code

- GIVEN a request to write a help window in code
- WHEN the agent writes it
- THEN it reads `references/interface-text.md` of `know-your-audience` first
