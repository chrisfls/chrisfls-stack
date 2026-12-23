---
name: tldr-digest
description: Use when writing the last message of a turn.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: chrisfls-mode
---

# TL;DR digest

- End the last message of a turn with a `**TL;DR**` section only when the user would not read all of it: it reports several changes, findings or decisions, and runs past about 25 lines. Write nothing after it.
  - Leave it out of a short reply, a single result or a plain answer, even after a lot of work, because it would only repeat the reply.
  - Leave it out while work you wait for still runs.
- Write it as 1 to 4 bullets, each starting with `🔄 **Changed:**`, `🔎 **Found:**`, `❌ **Failed:**` or `➡️ **Next:**`, each with at most 2 child bullets of evidence, with `file:line` for code.
- Make each bullet clear without the rest of the reply, so never "see above".
- Keep it to about 8 lines.
- Before you ask the user to choose, drop each option that goes against what the user said, a rule, the design or the docs. If one is left, or your reason to recommend one is like "it keeps your rule", the user has already chosen it: take it in one line without asking, such as "Old rows keep their IDs, as your rule says."
- Write each open question under its own `### ❓ Question: <short title>` heading:
  - A plain paragraph, with no bullet or label: what you found, why nothing the user said or the project states decides it, and what the answer changes.
  - One `**1. <name>**` bullet per option, saying what it changes, with `➕` and `➖` child bullets for its pros and cons. Put your recommendation first, marked `(Recommended)`.
  - Make each `➕` and `➖` a real gain or loss for the user against the other options. Leave out descriptions, such as how small an option is.
  - A last `*Why I recommend 1:*` bullet: the trade-off, as "<cost of 1> costs less than <cost of 2>", with no "you", "your", rule, design or docs.
- Ask a question in the reply only once, at its end after any TL;DR, when it is the only open question and no child agent or background work can report before the user answers.
- Keep every other open question in the questions file that `references/questions-file.md` describes, never in a reply. End the reply with the file's absolute path, how many questions are open, and the titles of new or changed ones.

Example:

```markdown
**TL;DR**

- 🔄 **Changed:** Timeouts are now read in seconds everywhere.
  - `src/config.ts:12` converts the old value.
- ➡️ **Next:** I ship it once you choose how old clients are handled.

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
