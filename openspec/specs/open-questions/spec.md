# open-questions Specification

## Purpose

Where an agent keeps the questions it asks the user, so that it asks each one once and the user can answer each by a stable name.

## Requirements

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

### Requirement: Stable numbers and reading the file

The questions file SHALL number each question in its heading and never reuse or change a number. At each user message the agent SHALL read the file before anything else, act on each answer in it or in the message, and delete each settled question. A question that new facts change SHALL be rewritten in place, keep its number and be marked as changed until the next user message.

#### Scenario: The user answers in the file

- GIVEN a questions file with questions 1 to 3, and the user's answer on the `**Answer:**` line of question 2
- WHEN the user sends a message
- THEN the agent reads the file, acts on the answer and deletes question 2
- AND questions 1 and 3 keep their numbers

### Requirement: Questions on a machine with a panel

On a machine with a panel, the `panel` skill SHALL tell the agent to ask with the harness's own question tool when nothing else can go on without the answer. It SHALL tell an agent whose harness has no such tool to ask that question in the panel, never in the chat. While other work can go on, every agent SHALL ask in the panel, with or without such a tool. The reply SHALL say only how many questions wait in the panel, with the thread's link, and SHALL NOT repeat one.

#### Scenario: A question while a subagent works

- GIVEN a machine with a panel, a question only the user can decide, and a subagent that is still working
- WHEN the agent asks the question
- THEN it asks in the panel and goes on with its work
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

### Requirement: Amp threads ask in the panel

In a project with a panel, the Amp adapter SHALL add the line that names the `panel` skill to the first message it sees of a thread. A reply in the panel SHALL come into the Amp thread that asked, on a runner, in an orb or in a terminal, with no action of the user in Amp. A reply that Amp does not take SHALL stay in the panel, and SHALL go again.

#### Scenario: An answer to a thread on a runner

- GIVEN a panel on the user's Mac, and an Amp thread on its runner that asked in the panel and ended its turn
- WHEN the user answers in the panel
- THEN the answer comes into that thread as a message, and the thread goes on

### Requirement: Cloud machines reach the panel only with a key

A panel SHALL contact no relay until the user makes a key for cloud machines. With the key, an agent on a cloud machine SHALL ask, report and show files in the panel on the user's computer, end-to-end encrypted, with no private network between them, and only for projects that the panel takes. The user SHALL be able to choose the relay's address. The key MUST NOT be printed. Once the user ends the key, it SHALL be refused.

#### Scenario: A question from an orb

- GIVEN a panel on the user's Mac, and its key as a secret of the user's orbs
- WHEN an agent in an orb asks in the panel, shows a picture, and ends its turn
- THEN the user sees the question and the picture in the panel on the Mac
- AND the answer comes into the orb's thread

#### Scenario: A panel without a key

- GIVEN a panel that no key was made for
- WHEN it starts
- THEN it connects to no relay

### Requirement: No approval of a lasting step in the panel

The agent MUST NOT take an answer in the panel as approval for a step that can't be undone or that other people see. It SHALL ask for that with the harness's question tool, or else at the end of the reply under a `### ⚠️ Your approval: <the step>` heading.

#### Scenario: A deletion without a backup

- GIVEN a machine with a panel, a harness without a question tool, and a deletion that nothing can bring back
- WHEN the agent needs the user's approval for it
- THEN the reply ends with the question under `### ⚠️ Your approval:`
- AND the panel does not get it
