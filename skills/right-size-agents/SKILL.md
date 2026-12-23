---
name: right-size-agents
description: Use when starting a subagent or a thread, or handing work to another agent.
user-invocable: false
disable-slash-command: true
---

# Right-size agents

Pick model and thinking for a subagent or new thread, never for your own work. Start agents as [[skill:orchestrate]] says.

## Models

Picks name Anthropic's models, set for Haiku 5.5, Sonnet 5.6 and Opus 5.6. On another provider's models, change each pick in two steps:

1. Take the newest of the family in the same place in the list below.
2. For a Sonnet or Opus pick, raise the thinking two levels: low to high, medium or high to extra high.

Take step 2 also when an older Sonnet or Opus runs the pick, such as Opus 5.5.

- Anthropic: Haiku, Sonnet, Opus, Fable.
- OpenAI: Luna, Terra, Sol, Astra.
- Google: only Hydrogen and Neon. Hydrogen for Haiku and for Sonnet low; Neon for the rest. Never Argon, Carbon or an older Google model.

Read [[skill:harnesses]] for the exact values to pass.

## Exceptions, as written

- Researching a job to rate it, good first when in no hurry: Haiku high.
- Finding where work stands: Sonnet low.
- Deciding in the user's place: Opus extra high.
- A general helper for mixed or unknown work: Sonnet medium, or Opus low if complex.
- A thread leading agents or a long session: Opus low.
- Driving a live app like a user: Sonnet low.

## Axes

Weigh other jobs on three axes, 0 by default:

- Thinking: -1 rote, the request says what and how; 1 judgment, real trade-offs or more trust than usual, such as long or complex text. Take the requester's word for simple, mechanical, everyday or demanding.
- Degrees: four or more places named in the job that must agree make its weight 2 in place of thinking, not added. Sections of one text are one place.
- Volume: from 1,000,000 characters read, many independent items or no bound, take 1 off, not below -1.

## Tasks

Add the weight of its one main task:

- Scanning, such as finding, collecting, checking or comparing sources: 1.
- Analysis, such as understanding code or tracing a cause: 3.
- Changing existing code: 3.
- Reviewing a code change or findings, or revising text: 4.
- Writing new code: 6.
- Planning, new ideas, architecture or reviewing a design: 7.

By total, as written: 0 Haiku low; 1 Haiku medium; 2 Haiku extra high; 3 or 4 Sonnet low; 5 or 6 Sonnet medium; 7 Opus low; 8 or 9 Opus high.

Split a job spanning tasks into one agent each, or take their highest pick.

## Escalation

- After a failure, don't rate again: from Haiku go to Sonnet medium, from Sonnet to Opus low, from Opus to high, then extra high.
- A critical review, plan or code change: at least Opus high.
- Never Fable or max thinking, unless the user names it.

Critical: a mistake would deeply and irreversibly affect a person or group, not just a sensitive subject.
