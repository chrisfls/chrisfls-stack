# Without a question tool

- Ask a question in the reply only once, at its end after any TL;DR, when it is the only open question and no child agent or background work can report before the user answers.
- Keep every other open question in the questions file that `questions-file.md`, beside this file, describes, never in a reply. Write it there as soon as it comes up, because the file interrupts nobody. End the reply with the file's absolute path, how many questions are open, and the titles of new or changed ones.

Write each open question, in the reply or in the file, under its own `### ❓ Question: <short title>` heading:

- A plain paragraph, with no bullet or label: what happens now, why nothing the user said or the project states decides it, and what the answer changes.
- One `**1. <name>**` bullet per option, saying what it changes, with `➕` and `➖` child bullets for its pros and cons. Put your recommendation first, marked `(Recommended)`.
- Make each `➕` and `➖` a real gain or loss for the user against the other options. Leave out remarks that only describe an option, such as how small it is.
- A last `*Why I recommend 1:*` bullet: the trade-off that tips it, with no "you", "your", rule, design or docs in it.

Example:

```markdown
### ❓ Question: old clients

Two clients still send the timeout in milliseconds. Neither the issue nor the docs say whether they must keep working. The answer decides whether this ships today.

- **1. Accept milliseconds until March (Recommended)**: a value over 1000 reads as milliseconds, with a warning.
  - ➕ Neither client breaks.
  - ➖ Code to remove in March.
- **2. Seconds only, now**: every value reads as seconds.
  - ➕ Ships today, with no extra code.
  - ➖ Both clients time out until they update.
- *Why I recommend 1:* Code kept until March costs less than two broken clients.
```
