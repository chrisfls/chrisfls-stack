---
name: hold-your-questions
description: Use when you have a question for the user.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: chrisfls-mode
---

# Hold your questions

A question in the middle of the work interrupts the user, and gets lost among progress reports. Hold your questions, and ask them all together once no work can go on without the answers.

## Settle it first

Write your reason to recommend an option before you ask. If it says "you" or "your", or cites a rule, the design or the docs, such as "it keeps your rule", the user has already chosen: ask nothing about it, and take that option in one line, such as "Old rows keep their IDs, as your rule says."

## With a built-in tool for questions

Ask only with the tool your harness has for asking the user, approvals included. Never write a question, or its options, in a reply.

- While you, a child agent or background work can still go on, ask nothing. If your turn ends meanwhile, close the reply with the questions you hold, by title only, and what they wait for, such as "I hold 2 questions until the import is done: euro format, old invoice numbers."
- Once nothing else can go on, put every question you hold in one call of the tool, or in as few as it takes, as the last step of your turn.
- Ask at once when the user wants the questions now.
- When the user closes the tool without an answer, end the turn with the titles alone, and wait. They may want to think, or to say something else first.
- Write each question so that it stands alone, because the user may see only the tool's window: what you found, why nothing the user said or the project states decides it, and what the answer changes.
- Say for each option what the user gains and loses against the others. Put your recommendation first, marked `(Recommended)`, with the trade-off that tips it.
- A subagent reports its question to you, and you ask it.

## Without one

Read `references/without-a-question-tool.md`, and follow it in place of the section above.
