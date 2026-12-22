## ADDED Requirements

### Requirement: Size the model of a new thread

When `dispatch` starts a thread, the agent SHALL pick its model and thinking from the command's work, as `right-size-agents` says, and SHALL pass them as `harnesses` says. It MUST NOT leave the new thread on the dispatching thread's model unless that is the pick.

#### Scenario: A small model passes on a large task

- GIVEN the dispatching thread runs on Haiku, and no thread works on the subject
- WHEN the user has it start a new thread to design and write an import feature
- THEN the new thread starts on the model that `right-size-agents` picks for that work, not on Haiku
