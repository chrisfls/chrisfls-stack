---
name: know-your-audience
description: Use when writing text that people other than the user will read.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
---

# Know your audience

Write text that other people read for its destination and reader: their role, team and ownership of the code. Replies to the user follow [[skill:straight-answers]].

## Every destination

- Before you reply, read the whole thread. Check each claim against its source, such as the code, diff or ticket.
- Lead with the outcome or what the reader must do. Never restate their request.
- Add a sentence only for what went wrong, what differs from the request, or what the reader must still do. Leave out their routine steps, such as a merge.
- Leave no sentence open to two readings.
  - Put "only" and "not" next to the word they change.
  - Point "this" and "which" at one noun, never a whole clause.
  - Leave out slashes and "(s)".
  - Make link text say where it goes.
- Back each claim the reader cannot check in the diff with a link to its source: the code's lines at a pushed commit, never a branch, or the ticket, doc or message behind a business rule.
- Cite only what every reader can open: the text's own scope, such as a repository of the same organization and visibility, or a public one. Never cite another scope, such as a personal repository or note in an organization's text, nor rule files, skills or local paths. The reason must stand on its own.
- Read first what a team skill or repository file says about a destination. It wins.

## Config

First run `<this skill's folder>/../../scripts/skill-config.sh know-your-audience <folder>...`, which prints what the user and their team put in the openings below. Each `<folder>` is one that a "Skill config of" line of the session context names, the winner first. With no such line, run it without any.

- `Shape of <destination>`, one file or value: its shape, instead of this skill's.
- `Addenda`, a list: more rules.

## Destinations

Before you write, read the file in `references/` that an item names. Write each text with [[skill:unslop]], except an uncommitted agent brief. Where an item says `hard-unslop`, a subagent corrects the finished text once, before it is committed, sent or shown for approval. Size it as `chrisfls-stack:right-size-agents` says, and give it [[skill:hard-unslop]] to follow, the text, its reader, destination and addenda.

- Commit message: the project's subject format, and why in the body.
- Pull request title and body: `pull-requests.md`, then `hard-unslop`.
- Review reply: `review-replies.md`, then `hard-unslop`.
- Ticket comment: `ticket-comments.md`.
- Chat message, email: `chat-messages.md`, then `hard-unslop`.
- Docs: `docs.md`, then `hard-unslop`.
- Interface text, such as a tooltip, status or help: `interface-text.md`.
- Code comment, docstring: `code-comments.md`.
- Agent instructions, such as a skill, prompt or subagent's brief: `agent-instructions.md`.

- Never correct code, quotes, generated and vendored files, or a third party's text.
- Fragments are fine in commit subjects, titles, headings and tables.
- Hurry rule: skip the `hard-unslop` subagent.
