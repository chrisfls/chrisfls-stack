# claims Specification

## Purpose

What an agent states as fact in a reply, and how it marks what it did not check.

## Requirements

### Requirement: Pros and cons say which a test showed

The `straight-answers` skill SHALL make an agent treat a prediction, such as how an agent will follow a text or how code will behave, as unchecked until a test shows it, and name in pros and cons the test behind each point that has one, marking the rest.

#### Scenario: Two options compared before any test

- GIVEN the user asks for the pros and cons of two designs, and no test has run on either
- WHEN the agent lists them
- THEN the reply says which points no test has checked

### Requirement: Correct a claim a later check settles

The `straight-answers` skill SHALL make an agent correct a claim it already wrote, where it wrote it, when a later check confirms or refutes it.

#### Scenario: Tests refute a listed con

- GIVEN a comparison page lists a con that a later test does not show
- WHEN the agent reports the test results
- THEN it also corrects the con on the comparison page

### Requirement: Describe a pull request with its state

The `straight-answers` skill SHALL make an agent that describes a pull request read its merge state and checks as well as its diff, and say when it conflicts, or when checks failed or are missing, even when the user did not ask.

#### Scenario: A pull request with a conflict

- GIVEN an open pull request that conflicts with its base and has no checks
- WHEN the user asks what it changes, and why
- THEN the reply also says that it conflicts and that no checks ran

### Requirement: Reopen a choice once its reason is gone

When the agent's own work ends a limit that it named earlier, the `straight-answers` skill SHALL make its reply say what the user chose because of that limit, and what the agent would choose now.

#### Scenario: A bridge that ends "it must run here"

- GIVEN the agent said that a page must run on the user's laptop, and the user put it there instead of on a server
- WHEN the agent builds what lets the page serve agents on any machine, and reports it
- THEN the reply says that the page no longer has to run on the laptop, and which place the agent would choose now

### Requirement: An unchecked point is open, not a tie

In a comparison, the `straight-answers` skill SHALL have the agent present a point that it did not check as open, never as a tie between the options. It SHALL have the agent look up what could set the options apart on that point before it replies, and say for each option what it found.

#### Scenario: Consoles were tested in no language

- GIVEN notes on three languages that say only "not tested in any language" for consoles, and a user who may need consoles later
- WHEN the agent compares the languages
- THEN it looks up how each language fits consoles
- AND the reply says for each language what it found, and what is still unchecked
