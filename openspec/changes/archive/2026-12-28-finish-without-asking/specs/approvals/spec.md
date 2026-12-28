## ADDED Requirements

### Requirement: Behavior that the goal needs

`no-gold-plating` SHALL have the agent add behavior that the request's goal needs, such as a new rule, without asking, and report it as its own call. It SHALL have the agent ask before changing behavior that neither the request nor its goal needs.

#### Scenario: The next step is a new rule

- GIVEN the user told the agent to keep going until a parser reads every date their customers write
- AND everything the present rules allow is done
- WHEN the next step is a new kind of rule that nobody has mentioned
- THEN the agent adds the rule and reports it, and does not ask whether to start

### Requirement: The rules are read again after a summary

`chrisfls-mode` SHALL have the agent say, in each summary of the conversation, that it must first read again the mode, the skill of each part that is on, `ask-before-notifying` and `check-dont-ask`.

#### Scenario: A long conversation

- GIVEN chrisfls mode is on, and the agent read `check-dont-ask`
- WHEN the agent writes a summary of the conversation to continue from
- THEN the summary tells it to read `check-dont-ask` and the mode's other skills again before it goes on
