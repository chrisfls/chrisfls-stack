# setup Specification

## Purpose

How each user chooses which of the plugin's optional behaviors hold in every conversation.

## Requirements

### Requirement: Recommended settings, or each one

The plugin SHALL ship a `setup-stack` command, outside the agent's skill list, that first asks whether the user wants the recommended settings or wants to choose each one. The recommended settings SHALL be a yes to every part, with questions in the chat. A user who chooses each one SHALL get one yes or no question for each part: the digest, holding questions, answers first, keeping work pushed, plain replies, and taking the initiative.

#### Scenario: The recommended settings

- GIVEN a user who runs the command for the first time
- WHEN they choose the recommended settings
- THEN the command asks nothing about a single part or a panel, and goes on to the text it would write

#### Scenario: Each one

- GIVEN a user who wants to choose
- WHEN they answer no to keeping work pushed and yes to the rest
- THEN the text names every skill but `keep-work-pushed` and `pre-commit-checks`

### Requirement: A script writes the text

`scripts/setup-instructions.sh` SHALL make the text for the user's instructions from `skills/setup-stack/references/instructions.md`, so that the same answers always give the same text, in the same order, whatever the order of the answers. No model SHALL write or reword it. The script SHALL refuse a choice that leaves out the answer for a part.

#### Scenario: The same answers

- GIVEN two users who give the same answers in a different order
- WHEN the script writes the text for each
- THEN both get the same text, byte for byte

#### Scenario: The user asks for other words

- GIVEN a user who wants a line of the text to say something else
- WHEN the agent writes the text
- THEN it writes the script's text, and tells the user to put their own rule outside its block

### Requirement: Only a block, and only after a yes

The command SHALL show the exact text and each file before it asks to write, and SHALL change nothing without a yes. The script SHALL change only its own block in the file, replace it on a later run, and remove it when every answer is no. It SHALL keep a file that is a link a link.

#### Scenario: A file with rules of the user's own

- GIVEN an instructions file with the user's rules above and below the block
- WHEN the script writes other answers
- THEN only the block changes

#### Scenario: No answer yet

- GIVEN a user who chose the recommended settings
- WHEN the command has shown the text and the file
- THEN the file has not changed until the user says yes

### Requirement: The file that each app loads

The script SHALL write to the file for all projects of each app the user names: Claude Code, Codex, Amp, OpenCode and Antigravity. For OpenCode it SHALL use Claude Code's file while OpenCode has none of its own, because one of its own would hide that file from it. It SHALL also write to a path, for a layer plugin's session context.

#### Scenario: The app loads it

- GIVEN the text written for Claude Code, Codex or Antigravity
- WHEN a session starts there
- THEN the first request to the model holds the text
