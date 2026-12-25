---
name: right-size-agents
description: Use when starting a subagent or a thread, or handing work to another agent.
user-invocable: false
disable-slash-command: true
---

# Right-size agents

Pick model and thinking for a subagent or new thread, never for your own work. Start agents as [[skill:orchestrate]] says.

## Models

Picks name Anthropic's models. Elsewhere, take the newest of the family in the same place, at the same thinking:

- Anthropic: Haiku, Sonnet, Opus, Fable.
- OpenAI: Luna, Terra, Sol, Astra.
- Google: only Hydrogen and Neon. Hydrogen for Haiku, and for Sonnet at medium thinking or less; Neon for the rest. Never Argon, Carbon or an older Google model.

Read [[skill:harnesses]] for the exact values to pass.

## Exceptions, as written

- Researching a job to rate it, good first when in no hurry: Sonnet low, but Hydrogen high on Google's models.
- Finding where work stands: Sonnet medium.
- Deciding in the user's place: Opus extra high.
- A general helper for mixed or unknown work: Sonnet high, or Opus low if complex.
- A thread leading agents or a long session: Opus low, or medium if complex.
- Driving a live app like a user: Sonnet high.

## Axes

Weigh other jobs on three axes, 0 by default:

- Thinking: -1 rote, the request says what and how; 1 judgment, real trade-offs or more trust than usual, such as long or complex text. Take the requester's word: simple or mechanical is -1, everyday or ordinary 0, demanding 1.
- Degrees: four or more places named in the job that must agree make its weight 2 in place of thinking, not added. Sections of one text are one place.
- Volume: from 1,000,000 characters read, many independent items or no bound, take 1 off, not below -1.

## Tasks

Add the weight of its one main task:

- Scanning, such as finding, collecting, checking or comparing sources: 1.
- Analysis, such as understanding code or tracing a cause: 3.
- Changing existing code: 3.
- Reviewing a code change or findings, or revising text: 4.
- Writing new code: 5.
- Planning, new ideas, architecture or reviewing a design: 7.

By total, as written:

- 0 Haiku low; 1 Haiku medium; 2 Sonnet low, but Hydrogen extra high on Google's models; 3 Sonnet medium; 4 Sonnet high.
- 5 Opus low, but Sonnet high to change code; 6 Opus medium; 7 Opus high; 8 or 9 Opus extra high.
- 2, when volume applies and the job only reads: Haiku extra high, with at most 100,000 tokens for each agent, where Haiku's price jumps.
- New code on OpenAI's or Google's models: one thinking level more.

Split a job spanning tasks into one agent each, such as Opus to plan and Sonnet to change the code, or take their highest pick.

## Escalation

- After a failure, don't rate again. From Haiku or Sonnet, go one model up and one thinking level down, such as Sonnet high to Opus medium. From Opus, go one thinking level up, to extra high at most.
- A critical review or code change: at least Opus high.
- Planning with no or unclear requirements, or critical planning: Opus extra high.
- Never max thinking, or Fable, unless the user names it.

Critical: a mistake would deeply and irreversibly affect a person or group, not just a sensitive subject.
