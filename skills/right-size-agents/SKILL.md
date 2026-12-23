---
name: right-size-agents
description: Use when starting a subagent or a thread, or handing work to another agent.
user-invocable: false
disable-slash-command: true
---

# Right-size agents

Pick model and thinking for a subagent or new thread, never for your own work. Start agents as [[skill:orchestrate]] says.

## Models

The picks here are for Haiku 5.5, Sonnet 5.6, Opus 5.6 and Fable 5.2. On OpenAI's or Google's models, or where only an older Sonnet or Opus runs, take the picks in `references/other-models.md` instead.

- Haiku: rote or narrow work.
- Sonnet: all other development, however hard, unless critical.
- Opus: planning, design, new ideas, and anything critical.
- Fable: only extreme originality, because it is less reliable than Opus.

Read [[skill:harnesses]] for the exact values to pass.

## Exceptions, as written

- Researching a job to rate it, good first when in no hurry: Haiku high.
- Finding where work stands: Sonnet medium.
- Deciding in the user's place: Opus extra high.
- A general helper for mixed or unknown work: Sonnet high, or extra high if complex.
- A thread leading agents or a long session: Opus low, or medium if complex.
- Driving a live app like a user: Sonnet high.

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

By total, as written:

- Planning, new ideas, architecture or design: up to 6 Opus medium; 7 Opus high; 8 or more Opus extra high.
- New code: Sonnet extra high, whatever the total.
- The rest: 0 Haiku low; 1 Haiku medium; 2 Haiku extra high; 3 Sonnet medium; 4 or 5 Sonnet high; 6 or more Sonnet extra high.

Split a job spanning tasks into one agent each, or take their highest pick.

## Escalation

- After a failure, don't rate again. From Haiku or Sonnet, go one model up and one thinking level down, such as Sonnet extra high to Opus high. From Opus, go one thinking level up, to extra high at most.
- A critical review or code change: at least Opus high.
- Planning with no or unclear requirements, or critical planning: Opus extra high.
- Fable low: only when the user wants ideas nobody would expect, and a wrong one costs little. If unsure, Opus high.
- Never max thinking, or Fable for anything else, unless the user names it.

Critical: a mistake would deeply and irreversibly affect a person or group, not just a sensitive subject.
