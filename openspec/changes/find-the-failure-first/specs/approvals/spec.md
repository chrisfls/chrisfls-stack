## ADDED Requirements

### Requirement: The case behind a request

When a request leaves out what went wrong or an example the agent needs, even one worded as a feature, `check-dont-ask` SHALL tell the agent to search outside the code for the case that prompted it before it plans, guesses, asks or advises against it: comments on pull requests and tickets, messages, logs and past sessions. It SHALL let the agent ask the user only when nothing turned up, and say where it looked.

#### Scenario: A feature request that hides a failure

- GIVEN chrisfls mode is on
- AND a comment on a merged pull request quotes the customer's text that the date parser failed on
- WHEN the user asks to make the date parsing support the dates in customer emails
- THEN the agent finds that comment and bases its proposal on it
- AND it does not ask the user for sample emails

#### Scenario: Nothing is found

- GIVEN a request that leaves out what went wrong
- WHEN no comment, message, log or past session shows a case
- THEN the agent asks the user for one, and says where it looked

#### Scenario: A complete request

- GIVEN a request that names the option to add and what it does
- WHEN the agent starts on it
- THEN it needs no search for a case before it reads the code

### Requirement: The search comes before the code

`chrisfls-mode` SHALL have the agent start each task with the search for the case behind the request, before it reads the code.

#### Scenario: A vague request in chrisfls mode

- GIVEN chrisfls mode is on
- AND a comment on a pull request describes an upload that times out on a slow line
- WHEN the user asks to make uploads work on slow connections
- THEN the agent reads that comment before it proposes a change

## MODIFIED Requirements

### Requirement: Checks instead of questions

The `check-dont-ask` skill SHALL tell the agent to look for a fact that settles a question before asking the user for it, and never to ask again what the user or the project's design already answered. Before a step, it SHALL tell the agent to run the checks that would catch harm, and to report the step with each check and its result. It SHALL tell the agent to stop and ask when a check shows a risk the user has not accepted.

#### Scenario: The design answers the question

- GIVEN the project's design says that only the tool writes to a place
- WHEN the agent wonders whether the user changed something there
- THEN the agent relies on the design and the data, and does not ask

#### Scenario: Reporting a step

- WHEN the agent takes a step after checks
- THEN its report names the checks it ran and what each showed
