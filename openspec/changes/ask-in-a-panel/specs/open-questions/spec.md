# open-questions Specification

## ADDED Requirements

### Requirement: Questions on a machine with a panel

On a machine with a panel, the `panel` skill SHALL tell the agent to ask with the harness's own question tool when nothing else can go on without the answer, and otherwise in the panel while the work goes on. The reply SHALL say only how many questions wait in the panel, with the thread's link, and SHALL NOT repeat one.

#### Scenario: A question while a subagent works

- GIVEN a machine with a panel, a question only the user can decide, and a subagent that is still working
- WHEN the agent asks the question
- THEN it asks in the panel and goes on with its work
- AND the reply says that one question waits in the panel

#### Scenario: Nothing else to do

- GIVEN a harness with a question tool, and no work that can go on without the answer
- WHEN the agent asks the question
- THEN it uses the harness's own question tool

### Requirement: No approval of a lasting step in the panel

The agent MUST NOT take an answer in the panel as approval for a step that can't be undone or that other people see. It SHALL ask for that with the harness's question tool, or else at the end of the reply under a `### ⚠️ Your approval: <the step>` heading.

#### Scenario: A deletion without a backup

- GIVEN a machine with a panel, a harness without a question tool, and a deletion that nothing can bring back
- WHEN the agent needs the user's approval for it
- THEN the reply ends with the question under `### ⚠️ Your approval:`
- AND the panel does not get it

## MODIFIED Requirements

### Requirement: A lone question in the reply

On a machine without a panel, the `tldr-digest` skill SHALL let the agent ask a question at the end of a reply, after any TL;DR, only when it is the only open question and no child agent or background work can report before the user answers. The agent SHALL ask it in that reply only.

#### Scenario: One question, nothing running

- GIVEN a machine without a panel, and a turn that ends with one open question, and no child agent or background work still running
- WHEN the agent writes its last reply
- THEN the reply ends with the question under its `### ❓ Question:` heading

### Requirement: Other questions in a questions file

On a machine without a panel, the `tldr-digest` skill SHALL tell the agent to keep every other open question in a Markdown questions file outside every repository, with an `**Answer:**` line under each question, and never in a reply. The reply SHALL end with the file's absolute path, how many questions are open, and the titles of new or changed ones.

#### Scenario: A child reports while questions are open

- GIVEN a machine without a panel, two questions a reply asked that the user has not answered, and a child's report that raises a third
- WHEN the agent writes its reply
- THEN it writes all three questions to the questions file
- AND the reply names the file's path and the new question's title
- AND the reply does not repeat the two earlier questions
