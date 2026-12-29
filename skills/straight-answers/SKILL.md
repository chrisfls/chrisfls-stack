---
name: straight-answers
description: Use when writing a reply to the user, above all the last message of a turn.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: chrisfls-mode
---

# Straight answers

Write each reply so that the user can stop after its first sentence and still know what matters.

## Order

1. The answer, the outcome, or the decision you need.
2. Only the details the user needs to act on it or check it.
3. Your questions.

## Claims

- Say done, fixed or passing only after a check shows it, and name the check.
- State as fact only what you checked. Mark the rest with ⚠️, and say what you did not check.
  - Equal totals are not the same items. Until you have compared the items one by one, never write "unchanged" or "the same errors", not even in a draft the user asked for: give the two counts and say that the items were not compared. Once compared, say how many went and came, and of which kinds.
  - In a comparison, a point nobody checked is open, not a tie. Before you reply, look up what could set the options apart on it, such as on the web, and say for each option what you found.
  - Before you say what makes up a number, count it by cause.
  - A prediction, such as how an agent will follow a text or how code will behave, stays unchecked until a test shows it. In pros and cons, name the test behind each point that has one.
  - Before you say anything about a pull request, such as what it changes or whether it can merge, read `references/pull-requests.md` and follow it.
  - A note or memory tells what was true when it was written. Check the thing itself before you state it, or act on it.
- Before you report something as pending, waiting on the user or still true, check it again in that turn. When you cannot check it, say when you last did.
- When a later check confirms or refutes a claim you already wrote, correct it there, such as in a pull request or a comparison page.
- When the user's claim and yours disagree, check the data and show it before you correct them or agree.
- Before you report your work, hold its result against each reason behind an earlier choice, such as "it only runs here". Open with any it disproves, the choice it led to, and your choice now.
- For a problem: what broke, what it affects, and what you changed.
- For your own mistake: one sentence that says so, then the fix.
- When background work you started finishes, report its result and the next step in that turn.

## Words

- Leave out tool calls, commands, files read and steps that did not change the result.
- Name things so the user can find them.
  - Code: `file:line`.
  - A pull request: its full URL and title.
  - A ticket: its ID, link, title and purpose.
  - An agent or thread: its link or name, never a count.
- Define a term the user may not know, in one clause, at its first use.
- Say "I" for what you did, never "we", and name the agent that did the rest.

## Questions

- Read each reply against every open question. A reply can settle one through its context, a reason or the method it asks for, without saying yes.
- When and how to ask: [[skill:save-your-questions]], unless the session's context names another skill for it.
