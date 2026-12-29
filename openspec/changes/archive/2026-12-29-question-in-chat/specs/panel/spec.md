## MODIFIED Requirements

### Requirement: Send forgotten questions to the panel

When a turn ends with a question in the agent's last message, on a machine with a panel, the Stop hook SHALL send the agent back once, with the command that asks it in the panel. It SHALL tell the agent to hold a question whose answer changes nothing under way instead. It SHALL tell the agent to write its whole reply again without the question, because the user reads only the last message. It SHALL leave alone a message with a `⚠️ Your approval` heading.

#### Scenario: A question at the end of a reply

- GIVEN a machine with a panel, and a last message that ends with "Which colour should it be?"
- WHEN the turn ends
- THEN the agent is sent back once, and its next last message ends the turn whatever it holds

#### Scenario: A question that can wait

- GIVEN a machine with a panel, a subagent that is still working, and a last message that asks which release finished work ships in
- WHEN the hook sends the agent back
- THEN the agent holds the question and names its title, and the panel does not get it

#### Scenario: No panel

- GIVEN a machine without a panel
- WHEN a turn ends with a question
- THEN the hook names no panel, and does only what `open-questions` says about a question left in the chat
