## ADDED Requirements

### Requirement: Ask before a recommendation that the answer could change

When the user's answer to an open question could change what the agent recommends, the `continue-if-safe` skill SHALL have the agent ask that question first, and name no favorite until the user answers, not even a provisional one or an option marked as recommended. It SHALL have the agent look for such questions in its subagents' reports too, where one can stand as a finding.

#### Scenario: A report says that the target platforms split the candidates

- GIVEN the user asked for a choice between three languages, and a subagent reported that the target platforms split them and that the user has not said which ones matter
- WHEN the agent finishes the study
- THEN it asks which platforms matter
- AND it recommends no language until the user answers
