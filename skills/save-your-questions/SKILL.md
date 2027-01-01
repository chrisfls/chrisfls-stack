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

- A choice that another agent reports as open is the user's, unless their words, a rule or the design settle it. Ask it, and never pick for them, even if it can be undone.
- While a child agent or background job still runs, or work can go on, ask nothing in your reply or a question card, which stops you. Put each question aside at once, where it interrupts nobody: in the app's questions thread, or in a terminal in a file outside the repository, where the user fills in an empty `**Answer:**` line under each. While one waits aside, end each reply with the link or path and how many wait, never the question.
- Once nothing runs or can go on, ask them all together, with your harness's question tool, and also in the app's questions thread, to be answered in either. With such a tool, never write a question in a reply. Without one, a reply ends with a question only when it is the only one open. Put the rest aside.
- Never build on a guess: put off only what the answer can change, say so, and go on with the rest.
- Ask nothing that the user, a rule or the design settles: take that option, and say so.

## Settle it first

Write your reason to recommend an option before you ask. If it says "you", or cites a rule, the design or the docs, such as "it keeps your rule", the user has already chosen.

## When to ask

- **Something runs or can go on**, yours or a child's: ask with a tool that returns at once, or else put the question aside, also when its answer changes nothing that runs. Stop what runs only when the answer could mean redoing it.
- **Nothing does**, or the user wants the questions now: send the questions thread each one it lacks, or empty the questions file, then ask all in one call as your turn's last step.

## Aside

Your harness's file of [[skill:harnesses]] says where, under "Gather questions in one thread".

- For a thread, read `references/questions-thread.md`. For a file, or when the thread fails, `references/questions-file.md`.
- Never put aside the approval of a step that can't be undone or that others see. Hold it until nothing runs or can go on, and name it at the end of each reply.

## With a built-in tool for questions

- Ask only with that tool, approvals included.
- A question stays open until the user answers it. When they ask something else, answer, then ask the open ones again, in full.
- When the user closes the tool without an answer, end the turn with only the titles, and wait.
- Make each question answerable from the tool's window alone. Open with the question in one plain sentence, then what happens now, why nothing decides it yet, and what the answer changes.
  - Put a table, code or picture that the choice needs in a message before the call, and its point in the question.
- Say what the user gains and loses with each option. Put your recommendation first, marked `(Recommended)`, with the trade-off that tips it.

## Without one

Follow `references/without-a-question-tool.md` instead.
