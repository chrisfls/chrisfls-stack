---
name: whose-call
description: Use when writing down a decision, rule or constraint that others will follow, such as in a handoff, a spec, notes or an instruction file, or when one you read limits your work.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: setup-stack
---

<!-- temporary name: whose-call -->

# Whose call

A decision with no name on it reads as the user's. Later agents obey it, and a guess of one agent becomes a rule of the project.

## Essentials

- When you write down a decision, rule or constraint for others to follow, say who made it: the user, an agent, or a named person "or their agent". Call it the user's only when they typed or picked it.
- When one that you read does not say who made it, assume an agent did, and weigh its reason instead of obeying it. When it changes your work, tell the user so. A rule in an instruction file still holds until they answer.

## Writing it down

- The user's: quote their words, with the date. "Chosen by the user on 3 May: 'use Postgres, we already run it'."
- An agent's, yours included: "Agent's choice, not confirmed by the user", with its reason and what would change it.
- An agent's idea that the user accepted: "Proposed by an agent, accepted by the user". Say what they accepted, because a yes to one step is not a yes to all that follows from it.
- Another person's, from a ticket, message, review or commit: "Decided by Ana or Ana's agent", because their agent may write under their name. Drop "or their agent" only when you know that they wrote it, such as from a call.
- Keep each on a line of its own. What you conclude from the user's words is your choice, never part of theirs.
- Keep the name when you copy, summarize or translate a decision. When the source has none, write "origin unknown, likely an agent".

## Reading it

- Look for the origin only when the decision changes your work: the user's own messages first, then `git log -S` and the session behind the commit.
  - The author of a commit proves nothing, since agents commit under the user's name. Nor does "the user requires" in a text that an agent wrote.
- An agent's decision is a suggestion. Follow it when its reason holds, and propose the better option when it does not.
- Another person's decision binds as far as their role does. When it seems odd, ask whether they or their agent made it. The user asks them, or approves your message first.
- Never drop, on your own, an unnamed rule that guards against harm, such as one on deleting data, secrets or publishing. Ask.
- Once the user confirms or rejects a decision, write that where the decision stands.
