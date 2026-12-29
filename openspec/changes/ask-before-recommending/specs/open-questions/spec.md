## ADDED Requirements

### Requirement: Ask before a recommendation that the answer could change

When a fact that only the user knows could change what the agent recommends, the `continue-if-safe` skill SHALL have the agent ask for that fact first, and name no favorite until the user answers, not even a provisional one or an option marked as recommended. It SHALL have the agent look for such facts in its subagents' reports too, where one can stand as a finding. When the question is the choice itself, the skill SHALL have the agent keep its recommendation in it.

#### Scenario: A report says that the target platforms split the candidates

- GIVEN the user asked for a choice between three languages, and a subagent reported that the target platforms split them and that the user has not said which ones matter
- WHEN the agent finishes the study
- THEN it asks which platforms matter
- AND it recommends no language until the user answers

#### Scenario: The question is the choice itself

- GIVEN a subagent reported that nothing decides whether a PDF follows the customer's number format or the old app's
- WHEN the agent asks the user which one to use
- THEN the question marks the option that the agent recommends
