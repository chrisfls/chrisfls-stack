---
name: save-your-questions
description: Use when you have a question for the user.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: chrisfls-mode
---

# Save your questions

A question in the middle of the work interrupts the user, and gets lost among progress reports. Save your questions for the end, and ask them all together once no work can go on without the answers.

## Settle it first

Write your reason to recommend an option before you ask. If it says "you" or "your", or cites a rule, the design or the docs, such as "it keeps your rule", the user has already chosen: ask nothing about it, and take that option in one line, such as "Old rows keep their IDs, as your rule says."

## When the answer can change work under way

Never build on a guess. Put off only what the answer can change, a subagent's work too, and go on with the rest. Guesswork is not work that can go on.

- When your harness can ask without stopping the work, such as with a tool that returns at once and brings the answer later, ask there at once. Hold any other question, as below.
- When it can't, hold the question too, and say in the reply what you put off.

## With a built-in tool for questions

Ask only with the tool your harness has for asking the user, approvals included. Never write a question, or its options, in a reply.

- While you, a child agent or background work can still go on, hold your questions. If your turn ends meanwhile, close the reply with one line: how many questions you hold, what they wait for, and the titles of the new ones only, such as "I hold 2 questions until the import is done. New: euro format." Child agents end one by one, so a full list each time is spam.
- Once nothing else can go on, put every question you hold in one call of the tool, or in as few as it takes, as the last step of your turn.
- Ask at once when the user wants the questions now.
- A question stays open until the user answers it, even when they close the tool or ask about something else instead. Answer them, then put every open question in the next call, older ones included, each written out in full again.
- When the user closes the tool without an answer, end the turn with the titles alone, and wait. They may want to think, or to say something else first.
- Make each question answerable from the tool's window alone, because the chat behind it may have moved on. Open with the question in one plain sentence, then give the context in two to four short ones: what happens now, why nothing the user said or the project states decides it, and what the answer changes. Add an example when the words may be new to the user.
  - Never go back to the chat because the tool shows plain text only. Put a table, code or picture that the choice needs in a message or page before the call, and its point in the question.
- Say for each option what the user gains and loses against the others. Put your recommendation first, marked `(Recommended)`, with the trade-off that tips it.
- A subagent reports its question to you, and you ask it.

## Without one

Read `references/without-a-question-tool.md`, and follow it in place of the section above.
