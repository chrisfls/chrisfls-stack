---
name: questions
description: Use when the user calls it to see the open questions of the conversation's questions file, or to answer them by number.
disable-model-invocation: true
---

<!-- provisional name -->

# Questions

Show the user the open questions of this conversation's questions file in the chat, or write their answers into it, so that they need not open the file. Read `../tldr-digest/references/questions-file.md`, from this skill's folder, first: it says where the file lives, how it is written, and what to do with an answer.

- Find the questions file where that reference says. When there is none, or it holds no open question, say so in one line, and do nothing else.
- Without arguments, change nothing, and list the open questions in number order:
  - For each question, its number and title on one line, then one short line per option, with its number, its name, and `(Recommended)` where the file marks it.
  - Leave out the paragraphs, pros, cons and reasons.
  - End with one line on how to answer, such as `5=1 7=2` after the command.
- With arguments, read each number followed by `=` as the start of that question's answer, which runs to the next such number. The answer is an option's number or the user's own words.
  - Write each answer on its question's `**Answer:**` line, then act on each one as the reference says for answers, and delete each settled question.
  - Read arguments in any other form against every question, as the reference says for an answer in the chat.
  - Say in one line which numbers name no open question, and change nothing for them.
- When questions are still open after the answers, end the reply with the file's absolute path and how many questions are open.
