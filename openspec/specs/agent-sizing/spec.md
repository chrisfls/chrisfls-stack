# agent-sizing Specification

## Purpose

How the plugin picks a model and thinking level for an agent it starts, with every provider it supports.

## Requirements

### Requirement: Picks map to every provider by position

`right-size-agents` SHALL name its picks by Anthropic's models, Haiku, Sonnet, Opus and Fable, and SHALL list each supported provider's model families in the same order, fastest first. On another provider, the agent MUST take the newest model of the family in the same place, at the thinking it picked.

#### Scenario: Codex

- GIVEN an agent in Codex, on OpenAI's models
- WHEN the ladder picks Opus at low thinking for a subagent
- THEN it picks a Sol model at low reasoning effort

### Requirement: Google runs only on Hydrogen and Neon

On Google's models, the agent MUST take Hydrogen for a Haiku pick, and for a Sonnet pick at medium thinking or less, and Neon for every other pick. It MUST NOT pick Argon, Carbon or an older Google model.

#### Scenario: A general helper

- GIVEN an agent on Google's models
- WHEN the exceptions pick Sonnet at high thinking for a general helper
- THEN it picks Neon at high thinking

#### Scenario: Finding where work stands

- GIVEN an agent on Google's models
- WHEN the exceptions pick Sonnet at medium thinking
- THEN it picks Hydrogen at medium thinking

### Requirement: Harness files say how to set thinking, not which model

Each harness file under `skills/harnesses/references/` SHALL say, in its entry on starting a subagent with a model and thinking, how to set both, and which value sets extra high thinking where that was checked. It SHALL NOT map picks to models.

#### Scenario: Extra high thinking in Codex

- GIVEN an agent in Codex that picked extra high thinking
- WHEN it starts the subagent with `spawn_agent`
- THEN it passes `xhigh` as `reasoning_effort`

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
