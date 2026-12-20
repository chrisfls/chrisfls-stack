# naming Specification

## Purpose

How agents pick names that the user has not chosen, and mark them so that the user can settle them.

## Requirements

### Requirement: Names come from the user's words

An agent naming a thing SHALL use the word the user used for it, even when a text an agent wrote, such as a ticket, a plan or a session summary, uses another word. A name built on a word that agents wrote SHALL count as a name the agent invents, however widely the word has spread, until the user chooses that word, and SHALL be marked provisional when it names a new concept.

#### Scenario: A ticket uses another word than the user

- GIVEN the user asked for per-client settings layers, and an agent's ticket asks for a command that creates a client overlay
- WHEN an agent names the command
- THEN it names the command with the user's word

#### Scenario: Only agents used the word

- GIVEN the repository's docs, written by agents, call a kind of plugin an add-on, and the user has used no word for it
- WHEN an agent names a new command that creates one
- THEN it marks the command's name provisional

#### Scenario: The user's own word

- GIVEN the user asks for a function called remove_expired_sessions
- WHEN an agent writes it
- THEN it keeps that name and does not mark it provisional
