---
name: know-your-audience
description: Use when writing text that people other than the user will read.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
---

# Know your audience

Write text that other people read for its reader and destination. Replies to the user follow [[skill:straight-answers]] instead.

## Every destination

- Before you reply, read the whole thread, and check each claim against its source, such as the code, the diff or the ticket.
- Lead with the outcome or what the reader must do. Do not restate their request, or list it back.
- Add a sentence only for what went wrong, what differs from the request, or what the reader must still do. Leave out their routine steps.
  - Merging stacked pull requests.
- Leave no sentence open to two readings.
  - Put "only" and "not" next to the word they change.
  - Point "this" and "which" at one noun, never at a whole clause.
  - Leave out slashes, "(s)" and Latin abbreviations.
  - Write link text that says where the link goes.
- Back each claim the reader cannot check in the diff with a link to its source: the code's lines at a pushed commit, never at a branch, or the ticket, doc or message that sets a business rule.
- Cite only what every reader can open, from the text's own scope or a public one, such as a repository of the same organization and visibility. Never cite what belongs to another scope, such as a personal repository or note in an organization's text, nor rule files, skills or local paths. The reason must stand on its own.
- Write for the reader: their role, their team, whether they own the code.
- When a team skill or a repository file sets rules for a destination, read it first. It wins.

## Destinations

Write each text with [[skill:unslop]], except an agent brief that is not committed. Where an item below says `hard-unslop`, a subagent corrects the finished text once, before it is committed, pushed, sent or shown for approval. Size it as `chrisfls-stack:right-size-agents` says. Brief it with the text, its reader and its destination, and to follow [[skill:hard-unslop]] and return only the corrected text.

- Commit message: shape is the project's subject format, and the body says why.
- Pull request title and body: read `references/pull-requests.md` first. Then `hard-unslop`.
- Review reply: shape is in `references/review-replies.md`. Then `hard-unslop`.
- Ticket comment: shape is in `references/ticket-comments.md`.
- Chat message, email: shape is in `references/chat-messages.md`. Then `hard-unslop`.
- Docs: shape is in `references/docs.md`. Then `hard-unslop`.
- Interface text, such as a tooltip, status or help: shape is in `references/interface-text.md`.
- Code comment, docstring: shape is in `references/code-comments.md`.
- Agent instructions, such as a skill, a prompt or a subagent's brief: shape is in `references/agent-instructions.md`.

- Do not correct code, quotes, generated and vendored files, or text by someone other than the user or you.
- Fragments are fine in commit subjects, pull request titles, headings and tables.
- Keep emoji that a repository template requires.
- Hurry rule: skip the `hard-unslop` subagent.
