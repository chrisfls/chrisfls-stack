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

- A choice that shapes the product or the whole task, that you offered the user, such as which findings to fix, or that another agent reports as open, is theirs, unless autonomous mode is on, or their words about it, a rule or the design settle it, never a memory or a general wish to follow your advice. Ask it, and never pick for them, even if it can be undone.
- While a child agent or background job still runs, or work can go on, ask nothing in your reply or a question card, which stops you. Put each question aside at once: in T3 Code, Paseo, Orca or Amp, in the app's questions thread, never in a file, even when a summary names one. Elsewhere, in a file outside the repository, with an empty `**Answer:**` line under each. While one waits aside, end each reply with the link or path and how many wait, never the question.
- Once nothing runs or can go on, ask them all together, with your harness's question tool and also in the app's questions thread. With such a tool, never write a question in a reply. Without one, a reply ends with a question only when it is the only one open.
- Never build on a guess: put off only what the answer can change, say so, and go on with the rest.
- Ask nothing that the user, a rule or the design settles: take that option, and say so.

## Settle it first

Before you ask, write why you recommend an option. If it says "you", or cites a rule, the design or the docs, such as "it keeps your rule", the user has already chosen.

## When to ask

- **Something runs or can go on**: ask with a tool that returns at once, or put the question aside. Stop what runs only if the answer could mean redoing it.
- **Nothing does**, or the user wants the questions now: send the questions thread each one it lacks, or empty the questions file, then ask all in one last call.

## Aside

Your harness's file of [[skill:harnesses]] says where, under "Gather questions in one thread".

- For a thread, read `references/questions-thread.md`. For a file, `references/questions-file.md`.
- Never put aside the approval of a step that can't be undone or that others see. Hold it until nothing runs or can go on, and name it at the end of each reply.

## With a built-in tool for questions

- Ask only with that tool, approvals included.
- A question stays open until answered. After you answer anything else, ask it again, in full.
- When the user closes the tool without an answer, end the turn with only the titles, and wait.
- Make each question answerable from the tool's window alone. Open with the question in one sentence, then what happens now, why nothing decides it yet, and what the answer changes.
  - Put a table, code or picture that the choice needs in a message before the call, and its point in the question.
- Say what each option gains and costs the user. Put your recommendation first, marked `(Recommended)`, with the trade-off that tips it.

## Without one

Follow `references/without-a-question-tool.md` instead.
