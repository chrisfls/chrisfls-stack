## MODIFIED Requirements

### Requirement: A guided choice of where questions go

The plugin SHALL have `setup-stack` ask a user who chooses each setting where they want to answer agents' questions, one question at a time, and set up only what they choose. The chat SHALL be the default, and part of the recommended settings.

#### Scenario: The user keeps the chat

- GIVEN a computer with no panel
- WHEN the user runs the command and chooses the chat
- THEN nothing is installed, and the command asks nothing more

### Requirement: The digest asks nothing

The `tldr-digest` skill SHALL cover only the digest at the end of a long reply. The rules for questions SHALL live in `save-your-questions`, and in `panel` for a project with a panel. In such a project, `panel` SHALL replace only `save-your-questions`, and the digest SHALL stay in the reply. The text that `setup-stack` writes SHALL have the agent leave out a skill that the session's context replaces.

#### Scenario: A project with a panel

- GIVEN a project with a panel, and a user who chose the recommended settings in `setup-stack`
- WHEN the agent has a question for the user
- THEN it follows the `panel` skill, and has not read `save-your-questions`

#### Scenario: Results with a panel

- GIVEN a project with a panel, a user who chose the recommended settings in `setup-stack`, and a long report with nothing in the panel to review
- WHEN the agent ends its turn
- THEN the reply ends with the digest, and the panel notifies the user of nothing
