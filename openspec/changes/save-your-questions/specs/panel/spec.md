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
- THEN the hook does nothing

## ADDED Requirements

### Requirement: Take a question back from the panel

`panel.sh withdraw <name>` SHALL close an open question of the thread, so that nobody can answer it in the panel any more, show the reason there, and print the whole question for the agent to ask elsewhere. It MUST NOT withdraw a question that the user answered, or one where the user picked a choice and has not sent it, and SHALL print its state instead. `panel.sh open` SHALL NOT report a picked choice as an answer. When nothing else can go on, in a harness with a question tool, the agent SHALL withdraw the questions still open in the panel and ask them with that tool.

#### Scenario: Only the question is left

- GIVEN a question open in the panel, a harness with a question tool, and no other work that can go on
- WHEN the agent goes on
- THEN it withdraws the question and asks it with the question tool
- AND the panel takes no answer to it

#### Scenario: A choice picked but not sent

- GIVEN a question in the panel where the user picked a choice and has not sent it
- WHEN the agent runs `panel.sh withdraw` for it
- THEN the question stays in the panel with the user's choice
- AND the agent reads that the user still has to send it
