## ADDED Requirements

### Requirement: Questions held while work goes on

On a machine without a panel, in a harness with a question tool, the `hold-your-questions` skill SHALL tell the agent to ask nothing while it, a child agent or background work can still go on, unless the user wants the questions now. When a turn ends meanwhile, the reply SHALL say in one line how many questions it holds, what they wait for, and the titles of the new ones only.

#### Scenario: A child agent still works

- GIVEN a question only the user can decide, and a child agent that is still running
- WHEN the agent ends its turn
- THEN it has asked nothing
- AND the reply names the question's title and the work it waits for

#### Scenario: Child agents end one by one

- GIVEN two held questions that earlier replies named, and a second child agent that ends while a third still runs
- WHEN the agent reports it
- THEN the reply says that it holds two questions, and repeats neither title

### Requirement: Held questions asked together

On a machine without a panel, in a harness with a question tool, once nothing else can go on, the agent SHALL ask every held question together with that tool, approvals included. It SHALL NOT write a question in a reply, not even after the user closes the tool without an answer. Each question SHALL open with one plain sentence, and then give enough context to answer it from the tool alone.

#### Scenario: Nothing else can go on

- GIVEN two questions only the user can decide, and no work that can go on without the answers
- WHEN the agent asks
- THEN it asks both together with the harness's question tool

#### Scenario: The user closes the questions

- GIVEN the agent asked two questions with the harness's question tool
- WHEN the user closes it without an answer
- THEN the turn ends with the two titles, and the reply does not write the questions out

### Requirement: Open questions are not lost

A question SHALL stay open until the user answers it, even when the user closed the question tool or asked about something else. The next time the agent asks, it SHALL ask every open question again beside the new ones, each written out in full. `straight-answers` SHALL leave when and how to ask to `hold-your-questions`.

#### Scenario: A side question comes first

- GIVEN two questions that the user closed to ask about something else, and a new one from a child agent that has finished
- WHEN the agent has answered the user and nothing else can go on
- THEN it asks all three together with the harness's question tool

### Requirement: The digest asks nothing

The `tldr-digest` skill SHALL cover only the digest at the end of a long reply. The rules for questions SHALL live in `hold-your-questions`, and in `panel` for a project with a panel. In such a project, `panel` SHALL replace only `hold-your-questions`, and the digest SHALL stay in the reply. `chrisfls-mode` SHALL leave out a skill that the session's context replaces.

#### Scenario: A project with a panel

- GIVEN a project with a panel, and chrisfls mode on
- WHEN the agent has a question for the user
- THEN it follows the `panel` skill, and has not read `hold-your-questions`

#### Scenario: Results with a panel

- GIVEN a project with a panel, chrisfls mode on, and a long report with nothing in the panel to review
- WHEN the agent ends its turn
- THEN the reply ends with the digest, and the panel notifies the user of nothing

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
