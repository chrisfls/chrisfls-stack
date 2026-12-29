## ADDED Requirements

### Requirement: Questions held while work goes on

On a machine without a panel, in a harness with a question tool, the `save-your-questions` skill SHALL tell the agent to ask nothing while it, a child agent or background work can still go on, unless the user wants the questions now, or the harness can ask without stopping the work and the answer can change work under way. When a turn ends meanwhile, the reply SHALL say in one line how many questions it holds, what they wait for, and the titles of the new ones only.

#### Scenario: A child agent still works

- GIVEN a question only the user can decide, and a child agent that is still running
- WHEN the agent ends its turn
- THEN it has asked nothing
- AND the reply names the question's title and the work it waits for

#### Scenario: Child agents end one by one

- GIVEN two held questions that earlier replies named, and a second child agent that ends while a third still runs
- WHEN the agent reports it
- THEN the reply says that it holds two questions, and repeats neither title

### Requirement: No work on a guess

While a question is open, the agent SHALL put off the work that its answer can change, a child agent's included, and do the other work first. On a machine without a panel, it SHALL ask at once when the harness can ask without stopping the work, and otherwise once only work that needs an answer is left.

#### Scenario: One of two tasks needs an answer

- GIVEN two tasks, one of which depends on a choice that only the user can make, a harness with a question tool, and no panel
- WHEN the agent works on them
- THEN it finishes the other task, and asks with the question tool
- AND it has not changed the code that the choice decides

#### Scenario: A harness that can ask without stopping the work

- GIVEN a harness with a question tool that returns at once, no panel, a child agent that is still working, a question whose answer changes work under way, and one about when finished work ships
- WHEN the agent ends its turn
- THEN it has asked the first with that tool, and holds the second

### Requirement: Questions that can wait stay out of the panel

On a machine with a panel, the agent SHALL hold a question whose answer changes nothing under way until nothing else can go on. The reply SHALL say how many it holds, with the titles of the new ones only.

#### Scenario: A question that changes nothing under way

- GIVEN a machine with a panel, a subagent that is still working, and a question about when finished work ships
- WHEN the agent ends its turn
- THEN the panel does not get the question
- AND the reply says that the agent holds it, with its title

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

A question SHALL stay open until the user answers it, even when the user closed the question tool or asked about something else. The next time the agent asks, it SHALL ask every open question again beside the new ones, each written out in full. `straight-answers` SHALL leave when and how to ask to `save-your-questions`.

#### Scenario: A side question comes first

- GIVEN two questions that the user closed to ask about something else, and a new one from a child agent that has finished
- WHEN the agent has answered the user and nothing else can go on
- THEN it asks all three together with the harness's question tool

### Requirement: The digest asks nothing

The `tldr-digest` skill SHALL cover only the digest at the end of a long reply. The rules for questions SHALL live in `save-your-questions`, and in `panel` for a project with a panel. In such a project, `panel` SHALL replace only `save-your-questions`, and the digest SHALL stay in the reply. `chrisfls-mode` SHALL leave out a skill that the session's context replaces.

#### Scenario: A project with a panel

- GIVEN a project with a panel, and chrisfls mode on
- WHEN the agent has a question for the user
- THEN it follows the `panel` skill, and has not read `save-your-questions`

#### Scenario: Results with a panel

- GIVEN a project with a panel, chrisfls mode on, and a long report with nothing in the panel to review
- WHEN the agent ends its turn
- THEN the reply ends with the digest, and the panel notifies the user of nothing

## MODIFIED Requirements

### Requirement: Questions on a machine with a panel

On a machine with a panel, the `panel` skill SHALL tell the agent to ask with the harness's own question tool when nothing else can go on without the answer. It SHALL tell an agent whose harness has no such tool to ask that question in the panel, never in the chat. While other work can go on, every agent SHALL ask in the panel, with or without such a tool, each question whose answer can change work under way. The reply SHALL say only how many questions wait in the panel, with the thread's link, and SHALL NOT repeat one.

#### Scenario: A question while a subagent works

- GIVEN a machine with a panel, a question only the user can decide, whose answer changes the work under way, and a subagent that is still working
- WHEN the agent asks the question
- THEN it asks in the panel, and goes on with the work that the answer cannot change
- AND the reply says that one question waits in the panel

#### Scenario: Nothing else to do, with a question tool

- GIVEN a harness with a question tool, and no work that can go on without the answer
- WHEN the agent asks the question
- THEN it uses the harness's own question tool
- AND the panel does not get the question

#### Scenario: Nothing else to do, without a question tool

- GIVEN a harness without a question tool, and no work that can go on without the answer
- WHEN the agent asks the question
- THEN it asks in the panel and ends its turn
- AND the reply says that one question waits in the panel

### Requirement: A lone question in the reply

On a machine without a panel, in a harness without a question tool, the `save-your-questions` skill SHALL let the agent ask a question at the end of a reply, after any TL;DR, only when it is the only open question and no child agent or background work can report before the user answers. The agent SHALL ask it in that reply only.

#### Scenario: One question, nothing running

- GIVEN a machine without a panel, a harness without a question tool, and a turn that ends with one open question, and no child agent or background work still running
- WHEN the agent writes its last reply
- THEN the reply ends with the question under its `### ❓ Question:` heading

### Requirement: Other questions in a questions file

On a machine without a panel, in a harness without a question tool, the `save-your-questions` skill SHALL tell the agent to keep every other open question in a Markdown questions file outside every repository, with an `**Answer:**` line under each question, and never in a reply. The reply SHALL end with the file's absolute path, how many questions are open, and the titles of new or changed ones.

#### Scenario: A child reports while questions are open

- GIVEN a machine without a panel, a harness without a question tool, two questions a reply asked that the user has not answered, and a child's report that raises a third
- WHEN the agent writes its reply
- THEN it writes all three questions to the questions file
- AND the reply names the file's path and the new question's title
- AND the reply does not repeat the two earlier questions
