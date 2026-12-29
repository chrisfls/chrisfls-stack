## ADDED Requirements

### Requirement: A question left in the chat goes to the question tool

On a machine without a panel, when a turn ends with a question in the agent's last message, the plugin SHALL send the agent back once, with a note that says it comes from a hook and names the `save-your-questions` skill by its path. The note SHALL tell the agent to ask with the harness's question tool, or to hold the question while other work can go on, and then to write its whole reply again without it. The check SHALL ask no model.

#### Scenario: A question at the end of a reply

- GIVEN a user who said yes to Questions in `setup-stack`, no panel, a harness with a question tool, and a last message that ends with "Which colour should it be?"
- WHEN the turn ends
- THEN the agent is sent back once to its question tool, and its next last message ends the turn whatever it holds

#### Scenario: The tool fails

- GIVEN an agent that the check sent back, and a question tool that fails because no user is there
- WHEN the agent ends its turn
- THEN its reply holds the question again, as the note says

### Requirement: The check on the last message stays silent where it would do harm

Without a panel, the check MUST NOT send back an agent whose user did not turn `save-your-questions` on, through `setup-stack`, the project's instructions or a layer plugin's session context. It MUST NOT send back one that has no question tool, or, where the harness shows it, one in a run that no user watches.

#### Scenario: Rules not turned on

- GIVEN a user who said no to Questions, or never ran `setup-stack`, and no panel
- WHEN a turn ends with a question
- THEN nothing happens, even when the agent read the text of the setting in a file

#### Scenario: No question tool

- GIVEN Amp, or a session whose tools leave the question tool out, and no panel
- WHEN a turn ends with a question
- THEN the reply stays as it is

#### Scenario: Nobody to answer

- GIVEN `claude -p`, `codex exec` or `agy -p`
- WHEN the turn ends with a question
- THEN the reply stays as it is, with its question
