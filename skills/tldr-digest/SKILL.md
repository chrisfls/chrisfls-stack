---
name: tldr-digest
description: Use when writing the last message of a turn.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: setup-stack
---

# TL;DR digest

## Essentials

- End the last message of a turn with a `**TL;DR**` section only when it reports several changes, findings or decisions, and runs past about 25 lines. Leave it out of a short reply, a single result or a plain answer, even after a lot of work, and while work you wait for still runs.
- Write it as one to four bullets, clear without the rest of the reply, each starting with `🔄 **Changed:**`, `🔎 **Found:**`, `❌ **Failed:**` or `➡️ **Next:**`. Write nothing after it, except a question or where your open questions wait, with the titles of new ones.

## The section

- Give each bullet at most two child bullets of evidence, with `file:line` for code.
- Keep it to about 8 lines.

Example:

```markdown
**TL;DR**

- 🔄 **Changed:** Timeouts are now read in seconds everywhere.
  - `src/config.ts:12` converts the old value.
- ➡️ **Next:** I remove the old setting once both clients have updated.
```
