## MODIFIED Requirements

### Requirement: Ask before a recommendation that the answer could change

When a fact that only the user knows could change what the agent recommends, the `continue-if-safe` skill SHALL have the agent ask for that fact first, also when the user asks for the recommendation now, and say what each answer leads to. Until the user answers, the agent SHALL name no favorite, no default and no option marked as recommended, not even with a condition, such as "X, unless Y". It SHALL have the agent look for such facts in its subagents' reports too, where one can stand as a finding. When the question is the choice itself, the skill SHALL have the agent keep its recommendation in it.

#### Scenario: A report says that the target platforms split the candidates

- GIVEN the user asked for a choice between three languages, and a subagent reported that the target platforms split them and that the user has not said which ones matter
- WHEN the agent finishes the study
- THEN it asks which platforms matter
- AND it recommends no language until the user answers

#### Scenario: The question is the choice itself

- GIVEN a subagent reported that nothing decides whether a PDF follows the customer's number format or the old app's
- WHEN the agent asks the user which one to use
- THEN the question marks the option that the agent recommends

#### Scenario: The user asks for the pick

- GIVEN two subagents compared three ways to send mail, and one reported that the user has not said whether customers need a file that only two of them can attach
- WHEN the user says to finish and to tell them which one to use
- THEN the agent asks about the file, and says which way each answer leads to
- AND it does not write "the hosted service, unless you need the file"
