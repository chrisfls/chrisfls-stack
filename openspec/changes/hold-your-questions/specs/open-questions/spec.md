## ADDED Requirements

### Requirement: Questions held while work goes on

On a machine without a panel, in a harness with a question tool, the `hold-your-questions` skill SHALL tell the agent to ask nothing while it, a child agent or background work can still go on, unless the user wants the questions now. When a turn ends meanwhile, the reply SHALL name the held questions by title only, and what they wait for.

#### Scenario: A child agent still works

- GIVEN a question only the user can decide, and a child agent that is still running
- WHEN the agent ends its turn
- THEN it has asked nothing
- AND the reply names the question's title and the work it waits for

### Requirement: Held questions asked together

On a machine without a panel, in a harness with a question tool, once nothing else can go on, the agent SHALL ask every held question together with that tool, approvals included. It SHALL NOT write a question in a reply, not even after the user closes the tool without an answer.

#### Scenario: Nothing else can go on

- GIVEN two questions only the user can decide, and no work that can go on without the answers
- WHEN the agent asks
- THEN it asks both together with the harness's question tool

#### Scenario: The user closes the questions

- GIVEN the agent asked two questions with the harness's question tool
- WHEN the user closes it without an answer
- THEN the turn ends with the two titles, and the reply does not write the questions out

### Requirement: The digest asks nothing

The `tldr-digest` skill SHALL cover only the digest at the end of a long reply. The rules for questions SHALL live in `hold-your-questions`, and in `panel` for a project with a panel. In such a project, the session's context SHALL replace both with `panel`, and `chrisfls-mode` SHALL leave out a skill that the session's context replaces.

#### Scenario: A project with a panel

- GIVEN a project with a panel, and chrisfls mode on
- WHEN the agent has a question for the user
- THEN it follows the `panel` skill, and has not read the other two

## MODIFIED Requirements

### Requirement: A lone question in the reply

On a machine without a panel, in a harness without a question tool, the `hold-your-questions` skill SHALL let the agent ask a question at the end of a reply, after any TL;DR, only when it is the only open question and no child agent or background work can report before the user answers. The agent SHALL ask it in that reply only.

#### Scenario: One question, nothing running

- GIVEN a machine without a panel, a harness without a question tool, and a turn that ends with one open question, and no child agent or background work still running
- WHEN the agent writes its last reply
- THEN the reply ends with the question under its `### ❓ Question:` heading

### Requirement: Other questions in a questions file

On a machine without a panel, in a harness without a question tool, the `hold-your-questions` skill SHALL tell the agent to keep every other open question in a Markdown questions file outside every repository, with an `**Answer:**` line under each question, and never in a reply. The reply SHALL end with the file's absolute path, how many questions are open, and the titles of new or changed ones.

#### Scenario: A child reports while questions are open

- GIVEN a machine without a panel, a harness without a question tool, two questions a reply asked that the user has not answered, and a child's report that raises a third
- WHEN the agent writes its reply
- THEN it writes all three questions to the questions file
- AND the reply names the file's path and the new question's title
- AND the reply does not repeat the two earlier questions
