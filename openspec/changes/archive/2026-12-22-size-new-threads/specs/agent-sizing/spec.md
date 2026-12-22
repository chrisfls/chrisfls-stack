## ADDED Requirements

### Requirement: Harness files say how to start a thread on a picked model

Each harness file's entry on starting a thread for a ticket SHALL say how to start it on the picked model, with the picked thinking where the harness is known to take it, or what to give a user who starts it. It SHALL NOT map picks to models.

#### Scenario: A ticket's thread in T3 Code

- GIVEN an agent in T3 Code that picked Opus at medium thinking for a ticket
- WHEN it starts the ticket's thread with `t3_thread_launch`
- THEN it passes the model and its effort as `modelSelection`

### Requirement: Every new thread is sized

`harnesses` SHALL tell the agent to start every new thread on the model that `right-size-agents` picks, whichever skill starts the thread.

#### Scenario: A ticket found during other work

- GIVEN an agent on Haiku that must start a thread for a ticket about a design
- WHEN it looks up in `harnesses` how to start the thread
- THEN it picks the model with `right-size-agents` before it starts the thread
