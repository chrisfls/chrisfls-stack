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

- End the last message of a turn with a `**TL;DR**` section only when the user would not read all of it: it reports several changes, findings or decisions, and runs past about 25 lines. Write nothing after it, except a question or the titles of questions you hold.
  - Leave it out of a short reply, a single result or a plain answer, even after a lot of work, because it would only repeat the reply.
  - Leave it out while work you wait for still runs.
- Write it as one to four bullets, each starting with `🔄 **Changed:**`, `🔎 **Found:**`, `❌ **Failed:**` or `➡️ **Next:**`, each with at most two child bullets of evidence, with `file:line` for code.
- Make each bullet clear without the rest of the reply, so never "see above".
- Keep it to about 8 lines.

Example:

```markdown
**TL;DR**

- 🔄 **Changed:** Timeouts are now read in seconds everywhere.
  - `src/config.ts:12` converts the old value.
- ➡️ **Next:** I remove the old setting once both clients have updated.
```
