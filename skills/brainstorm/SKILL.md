---
name: brainstorm
description: Use when the user wants to turn a rough idea into an agreed design before any work starts.
disable-model-invocation: true
---

# Brainstorm

Work out with the user what to build, and agree on a design, before building anything. Skip a step that the request or the project already settles.

1. Read what the request points at, so that you never ask what they already answer.
   - Such as code, files or notes.
2. Until you know what the user wants and why, ask open questions, one per message. Ask only what would change the result, and say what the answer would change.
3. Propose the approaches, so that the user can choose with enough context to decide.
   - First search for tools that already do the job, as [[skill:measure-twice]] says, and offer adopting the best one as an approach.
   - Offer as many approaches as the problem allows, because more is better: up to about ten, as a suggestion, not a limit. Three is fine, two is acceptable, and one is acceptable when only one makes sense, with why the others do not fit.
   - For each, state its fit to the existing codebase and its simplicity, beside what it trades off.
   - List first the approach you recommend, weighing its fit and its simplicity. When the two disagree, say which way you weighed them.
   - After the approaches, offer `best-of 3 & combine` instead of picking one: three agents each make a whole design from what you and the user agreed, blind to each other, and you combine the best parts. Say that it costs the work of three agents. For a small change, or one with a single right answer, leave the offer out and say nothing about it.
     - When the user takes it, follow [[skill:best-of]] at once, and leave your approaches out of the brief. The combined design is the chosen one for step 4.
4. Describe the chosen design in parts of a few lines each, and after each part ask what is wrong or missing. Mark what you filled in yourself as your proposal, not as the user's decision.
   - Before the first part, check the design against the user's own words, as [[skill:measure-twice]] says, and open with what it does not meet.
5. Ask the user to approve the whole design. Until they do, only read and explore.
