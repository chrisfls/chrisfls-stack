---
name: chrisfls-mode
description: Use when the user turns chrisfls mode on or off, which turns the TL;DR digest, holding questions, straight answers, keeping work pushed and plain replies on or off together.
disable-model-invocation: true
---

# chrisfls mode

- Calling this skill turns every part below on, or every part off if all are on. Tell the user which.
- Reading it for another reason changes nothing.
- It starts off, unless the session's context turns it on, and lasts the conversation.

When this turns the parts on, read the skill each part names right away, before any other step of the task, not in a later turn. Leave out a skill that the session's context replaces with another, and read that other one when its situation comes up. While a part is on, follow it:

- TL;DR digest: [[skill:tldr-digest]], whenever you write the last message of a turn.
- Holding questions: [[skill:save-your-questions]], whenever you have a question for the user.
- Straight answers: [[skill:straight-answers]], in every reply to the user.
- Keeping work pushed: [[skill:keep-work-pushed]], whenever you change files in a Git repository.
- Plain replies: write replies to the user without the AI writing patterns that [[skill:unslop]] lists, with no separate correcting pass.

When this turns the parts on, also read `chrisfls-stack:ask-before-notifying` and `chrisfls-stack:continue-if-safe` right away. They are listed skills, which load only once the agent sees that they apply, and that can come too late, such as at a question that ends a turn.

Then start the task, and each later one, by choosing its search, if it needs one, as `chrisfls-stack:continue-if-safe` says under "Look before you ask", before you read the code. A complaint, or a change asked for in general words, needs its case, found with `find-case.sh`. The notes do not replace it.

- Say in each summary of the conversation which parts are on, and keep them so after it.
  - Say there too that the agent must first read this skill, the skill of each part that is on, `chrisfls-stack:ask-before-notifying` and `chrisfls-stack:continue-if-safe` again, because a summary drops their rules.
