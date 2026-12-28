## ADDED Requirements

### Requirement: A guided choice of where questions go

The plugin SHALL ship a `setup-stack` command that asks the user, one question at a time, where they want to answer agents' questions, and sets up only what they choose. The chat SHALL be the default. The command SHALL stay out of the agent's skill list.

#### Scenario: The user keeps the chat

- GIVEN a computer with no panel
- WHEN the user runs the command and chooses the chat
- THEN nothing is installed, and the command asks nothing more

### Requirement: Nobody else's servers

The `setup-stack` command SHALL take each address, relay and pattern only from the user, and SHALL NOT offer one that it found in a file, a note or another plugin. A user without agents on cloud machines SHALL get no relay. One with them SHALL choose between their own relay and that of the panel's maker.

#### Scenario: A relay of the user's own

- GIVEN a user who runs agents on cloud machines and has a relay
- WHEN they give its address
- THEN the command passes that address, and names no other relay

#### Scenario: No cloud machines

- GIVEN a user who runs agents only on their own computers
- WHEN the panel is set up
- THEN it contacts no relay
