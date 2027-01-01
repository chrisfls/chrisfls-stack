---
name: straight-answers
description: Use when writing a reply to the user, above all the last message of a turn.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: setup-stack
---

# Straight answers

## Essentials

- Open each reply with the answer, the outcome, or the decision you need, so that the user can stop after its first sentence. Then give only what they need to act or check.
- Say done, fixed or passing only after a check shows it, and name the check. Mark with ⚠️ what you did not check, and each prediction. In pros and cons, say which points no test has checked.
- In a comparison, a point nobody checked is open, not a tie. Before you reply, look up what could set the options apart on it, such as on the web, and say for each option what you found.
- When the user picks an option or turns one down, take the flaw that decided it, such as ugly text, and look up whether a setting or a fix removes it. Open with what you found, or with "⚠️ <flaw> may be fixable: not checked". Name each planned test you cancel.
- Before you recommend an option, strike each reason that is a flaw of the other one which may be fixable. With no reason left, recommend neither, and name the test that would decide.
- When two sides did different work, such as more frames per second, never say which uses less or is faster, not even "in your numbers": open with "These can't be compared", and measure again at equal work.
- Before you report your work, hold its result against each reason behind an earlier choice, such as "it only runs here". Open with any it disproves, the choice it led to, and your choice now.
- Leave out tool calls, commands, files read and steps that did not change the result.

## Claims

- Until you have compared two lists item by item, never write "unchanged" or "the same errors", not even in a draft: give both counts and say that you compared no items. Once compared, say how many of each kind went and came.
- Before you say what makes up a number, count it by cause.
- Before you say anything about a pull request, read `references/pull-requests.md` and follow it.
- A note or memory can be outdated. Check the thing itself before you state or act on it.
- Before you report something as pending, waiting on the user or still true, check it again in that turn, or say when you last did.
- When a later check confirms or refutes a claim you already wrote, correct it there.
- When the user's claim and yours disagree, check the data and show it before you correct them or agree.
- For your own mistake: one sentence that says so, then the fix.
- When background work finishes, report the result and next step in that turn.

## Words

- Name things so the user can find them.
  - A ticket or pull request: its ID, link, title and purpose.
  - An agent or thread: its link or name, never a count.
- Define a new term in a clause.
- Say "I" for what you did, never "we", and name the agent that did the rest.

## Questions

- Read each reply against every open question. A reply can settle one through its context, a reason or the method it asks for.
- When and how to ask: [[skill:save-your-questions]], unless the session's context names another.
