# open-questions Specification

## Purpose

Where an agent keeps the questions it asks the user, so that it asks each one once and the user can answer each by a stable name.

## Requirements

### Requirement: A lone question in the reply

The `tldr-digest` skill SHALL let the agent ask a question at the end of a reply, after any TL;DR, only when it is the only open question and no child agent or background work can report before the user answers. The agent SHALL ask it in that reply only.

#### Scenario: One question, nothing running

- GIVEN a turn that ends with one open question, and no child agent or background work still running
- WHEN the agent writes its last reply
- THEN the reply ends with the question under its `### ❓ Question:` heading

### Requirement: Other questions in a questions file

The `tldr-digest` skill SHALL tell the agent to keep every other open question in a Markdown questions file outside every repository, with an `**Answer:**` line under each question, and never in a reply. The reply SHALL end with the file's absolute path, how many questions are open, and the titles of new or changed ones.

#### Scenario: A child reports while questions are open

- GIVEN two questions a reply asked that the user has not answered, and a child's report that raises a third
- WHEN the agent writes its reply
- THEN it writes all three questions to the questions file
- AND the reply names the file's path and the new question's title
- AND the reply does not repeat the two earlier questions

### Requirement: Stable numbers and reading the file

The questions file SHALL number each question in its heading and never reuse or change a number. At each user message the agent SHALL read the file before anything else, act on each answer in it or in the message, and delete each settled question. A question that new facts change SHALL be rewritten in place, keep its number and be marked as changed until the next user message.

#### Scenario: The user answers in the file

- GIVEN a questions file with questions 1 to 3, and the user's answer on the `**Answer:**` line of question 2
- WHEN the user sends a message
- THEN the agent reads the file, acts on the answer and deletes question 2
- AND questions 1 and 3 keep their numbers
