---
name: save-your-questions
description: Use when you have a question for the user.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: setup-stack
---

# Save your questions

## Essentials

- A choice that another agent reports as open is the user's, unless their words, a rule or the design settle it. Ask it, even when either way can be undone, and never pick for them.
- Hold your questions until no work can go on without the answers, then ask them all together, with the tool your harness has for asking the user. When it has one, never write a question in a reply. Without one, a reply ends with a question only when it is the only one open and nothing else runs. Otherwise write all of them in full to one `questions.md`, in your session's folder for temporary files, and put only its path and the titles of new ones in the reply.
- Never build on a guess: put off only what the answer can change, say so, and go on with the rest.
- Ask nothing that the user, a rule or the design settles: take that option, and say so.

## Settle it first

Write your reason to recommend an option before you ask. If it says "you" or "your", or cites a rule, the design or the docs, such as "it keeps your rule", the user has already chosen.

## When to ask

- **The answer can change work under way, yours or a subagent's:** if one of your tools asks without stopping you, such as by returning at once, call it now, before you write the reply. If none does, hold the question.
- **The answer changes nothing under way**, such as when finished work ships: hold it all the same.
- **Nothing else can go on**, not even a child agent or background work: ask every question you hold in one call as your turn's last step.

## With a built-in tool for questions

- Ask only with that tool, approvals included.
- When your turn ends while you hold questions, close the reply with one line: how many questions you hold, what they wait for, and the titles of the new ones only, such as "I hold 2 questions until the import is done. New: euro format."
- Ask at once when the user wants the questions now.
- A question stays open until the user answers it, even when they ask about something else instead. Answer them, then put every open question in the next call, each written in full again.
- When the user closes the tool without an answer, end the turn with the titles alone, and wait.
- Make each question answerable from the tool's window alone. Open with the question in one plain sentence, then give the context in two to four short ones: what happens now, why nothing the user said or the project states decides it, and what the answer changes.
  - Never go back to the chat because the tool shows plain text only. Put a table, code or picture that the choice needs in a message or page before the call, and its point in the question.
- Say for each option what the user gains and loses against the others. Put your recommendation first, marked `(Recommended)`, with the trade-off that tips it.
- A subagent reports its question to you, and you ask it.

## Without one

Read `references/without-a-question-tool.md`, and follow it in place of the section above.
