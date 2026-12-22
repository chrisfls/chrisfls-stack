---
name: naming-things
description: Use when you must make up a name, or rename something, that the user has not named, such as a file, skill, function, branch or concept.
user-invocable: false
disable-slash-command: true
---

# Naming things

- Pick a clear name and move on, instead of stalling the work on it.
- Name a thing with the word the user used for it, even when a text an agent wrote, such as a ticket, a plan or a session summary, uses another word. Agents often swap the user's words for their own.
  - The user asked to archive old invoices, and a ticket says "vault": `archive-invoices`, not `vault-invoices`.
- Mark a name you invent as provisional only when it names a new concept or abstraction. Mark it in your reply, and with a `provisional name` comment in code where the format allows.
  - New concepts and abstractions: a module, type, skill, command or feature.
  - A name built on a word that agents wrote is one you invent, however widely the word has spread, until the user chooses that word.
  - When the user approves a design, syntax or plan you proposed, the names in it stay ones you picked, a syntax's keywords and tags included. Each stays provisional until the user chooses that name itself.
  - To settle provisional names later, the user runs [[skill:settle-names]].
- End a document that brings in new names, such as a design or a spec, with one `## Provisional names` list of every provisional name in it, in place of a comment on each one. Write "None" under it when the user chose every name.
  - The user called the config syntax you proposed perfect, and you write its design: the list still names the syntax's sections and keys, which you picked, and the module and command.
- Leave small local names unmarked.
  - Small local names: variables, parameters and private helpers.
- Ask first only when a name is hard to change later.
  - Hard to change later: a public API.
- Rename what the user named only when asked.
- Never infer what a thing is or does from its name alone. Check the code, the docs or the thing itself, above all for a provisional name.
