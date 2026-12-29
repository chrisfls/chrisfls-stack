# open-questions Specification

## Purpose

Where an agent keeps the questions it asks the user, so that it asks each one once and the user can answer each by a stable name.

## Requirements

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

### Requirement: Stable numbers and reading the file

The questions file SHALL number each question in its heading and never reuse or change a number. At each user message the agent SHALL read the file before anything else, act on each answer in it or in the message, and delete each settled question. A question that new facts change SHALL be rewritten in place, keep its number and be marked as changed until the next user message.

#### Scenario: The user answers in the file

- GIVEN a questions file with questions 1 to 3, and the user's answer on the `**Answer:**` line of question 2
- WHEN the user sends a message
- THEN the agent reads the file, acts on the answer and deletes question 2
- AND questions 1 and 3 keep their numbers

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

### Requirement: Amp threads ask in the panel

In a project with a panel, the Amp adapter SHALL add the line that names the `panel` skill to the first message it sees of a thread. A reply in the panel SHALL come into the Amp thread that asked, on a runner, in an orb or in a terminal, with no action of the user in Amp. A reply that Amp does not take SHALL stay in the panel, and SHALL go again.

#### Scenario: An answer to a thread on a runner

- GIVEN a panel on the user's Mac, and an Amp thread on its runner that asked in the panel and ended its turn
- WHEN the user answers in the panel
- THEN the answer comes into that thread as a message, and the thread goes on

### Requirement: Cloud machines reach the panel only with a key

A panel SHALL contact no relay until the user makes a key for cloud machines. With the key, an agent on a cloud machine SHALL ask, report and show files in the panel, with no private network between them, and only for projects that the panel takes. For a panel on the user's own computer, the messages SHALL go through a relay of the user's choice, end-to-end encrypted. The key MUST NOT be printed. Once the user ends the key, it SHALL be refused.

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

The `tldr-digest` skill SHALL cover only the digest at the end of a long reply. The rules for questions SHALL live in `save-your-questions`, and in `panel` for a project with a panel. In such a project, `panel` SHALL replace only `save-your-questions`, and the digest SHALL stay in the reply. The text that `setup-stack` writes SHALL have the agent leave out a skill that the session's context replaces.

#### Scenario: A project with a panel

- GIVEN a project with a panel, and a user who chose the recommended settings in `setup-stack`
- WHEN the agent has a question for the user
- THEN it follows the `panel` skill, and has not read `save-your-questions`

#### Scenario: Results with a panel

- GIVEN a project with a panel, a user who chose the recommended settings in `setup-stack`, and a long report with nothing in the panel to review
- WHEN the agent ends its turn
- THEN the reply ends with the digest, and the panel notifies the user of nothing

### Requirement: Cloud machines call a panel on a server themselves

For a panel on a server that the user's computer connects to, a cloud machine with the key SHALL call the panel's door for agents over HTTPS, with no relay. The computer that made the key SHALL bring each reply once into the thread that asked, waking its machine when it is paused, and SHALL need no login to Amp to do so for an orb. What wakes an orb MUST NOT carry text into its thread.

#### Scenario: A question from an orb to a server

- GIVEN a panel on a server that lets only `/api/inbox/agent/call` in from the internet, and its key as a secret of the user's orbs
- WHEN an agent in an orb asks in the panel, and the user answers
- THEN the answer comes once into the orb's thread
- AND the panel's page stays closed to the orb

#### Scenario: An answer to a paused orb

- GIVEN an orb that asked in the panel and has paused
- AND the computer that made the key is on, with no login to Amp
- WHEN the user answers
- THEN the orb wakes, and the answer comes once into its thread

#### Scenario: A call from someone else

- GIVEN someone who knows the address that wakes an orb
- WHEN they call it with a text of their own
- THEN nothing of that text reaches the thread

### Requirement: A guided choice of where questions go

The plugin SHALL have `setup-stack` ask a user who chooses each setting where they want to answer agents' questions, one question at a time, and set up only what they choose. The chat SHALL be the default, and part of the recommended settings.

#### Scenario: The user keeps the chat

- GIVEN a computer with no panel
- WHEN the user runs the command and chooses the chat
- THEN nothing is installed, and the command asks nothing more

### Requirement: Nobody else's servers

The `setup-stack` command SHALL take each address, relay and pattern only from the user, and SHALL NOT offer one that it found in a file, a note or another plugin. A user without agents on cloud machines SHALL get no relay. One with them SHALL choose between their own relay and that of the panel's maker.

#### Scenario: A relay of the user's own

- GIVEN a user who runs agents on cloud machines and has a relay
- WHEN they give its address
- THEN the command passes that address, and names no other relay

#### Scenario: No cloud machines

- GIVEN a user who runs agents only on their own computers
- WHEN the panel is set up
- THEN it contacts no relay

### Requirement: Ask before a recommendation that the answer could change

When a fact that only the user knows could change what the agent recommends, the `continue-if-safe` skill SHALL have the agent ask for that fact first, and name no favorite until the user answers, not even a provisional one or an option marked as recommended. It SHALL have the agent look for such facts in its subagents' reports too, where one can stand as a finding. When the question is the choice itself, the skill SHALL have the agent keep its recommendation in it.

#### Scenario: A report says that the target platforms split the candidates

- GIVEN the user asked for a choice between three languages, and a subagent reported that the target platforms split them and that the user has not said which ones matter
- WHEN the agent finishes the study
- THEN it asks which platforms matter
- AND it recommends no language until the user answers

#### Scenario: The question is the choice itself

- GIVEN a subagent reported that nothing decides whether a PDF follows the customer's number format or the old app's
- WHEN the agent asks the user which one to use
- THEN the question marks the option that the agent recommends

### Requirement: A question left in the chat goes to the question tool

On a machine without a panel, when a turn ends with a question in the agent's last message, the plugin SHALL send the agent back once, with a note that says it comes from a hook and names the `save-your-questions` skill by its path. The note SHALL tell the agent to ask with the harness's question tool, or to hold the question while other work can go on, and then to write its whole reply again without it. The check SHALL ask no model.

#### Scenario: A question at the end of a reply

- GIVEN a user who said yes to Questions in `setup-stack`, no panel, a harness with a question tool, and a last message that ends with "Which colour should it be?"
- WHEN the turn ends
- THEN the agent is sent back once to its question tool, and its next last message ends the turn whatever it holds

#### Scenario: The tool fails

- GIVEN an agent that the check sent back, and a question tool that fails because no user is there
- WHEN the agent ends its turn
- THEN its reply holds the question again, as the note says

### Requirement: The check on the last message stays silent where it would do harm

Without a panel, the check MUST NOT send back an agent whose user did not turn `save-your-questions` on, through `setup-stack`, the project's instructions or a layer plugin's session context. It MUST NOT send back one that has no question tool, or, where the harness shows it, one in a run that no user watches.

#### Scenario: Rules not turned on

- GIVEN a user who said no to Questions, or never ran `setup-stack`, and no panel
- WHEN a turn ends with a question
- THEN nothing happens, even when the agent read the text of the setting in a file

#### Scenario: No question tool

- GIVEN Amp, or a session whose tools leave the question tool out, and no panel
- WHEN a turn ends with a question
- THEN the reply stays as it is

#### Scenario: Nobody to answer

- GIVEN `claude -p`, `codex exec` or `agy -p`
- WHEN the turn ends with a question
- THEN the reply stays as it is, with its question
