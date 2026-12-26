## ADDED Requirements

### Requirement: A command to see and answer the questions

The `questions` command SHALL run only when the user starts it. Without arguments it SHALL list in the chat each open question of the questions file, with its number, title and options, and change nothing. With arguments that give a question's number and an answer, it SHALL write each answer on that question's `**Answer:**` line and act on it as for an answer in the file. When there is no questions file, or it holds no open question, it SHALL say so in one line.

#### Scenario: The user lists the questions from another machine

- GIVEN a questions file with questions 4, 5 and 7 open
- WHEN the user starts the command without arguments
- THEN the reply lists questions 4, 5 and 7, each with its title and options
- AND the file is unchanged

#### Scenario: The user answers by number

- GIVEN a questions file with questions 4, 5 and 7 open
- WHEN the user starts the command with `5=1 7=<their own words>`
- THEN the agent writes both answers into the file, acts on them and deletes questions 5 and 7
- AND question 4 stays open with its number
