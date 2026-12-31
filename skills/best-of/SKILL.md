---
name: best-of
description: Use when the user wants several agents to do the same task without seeing each other's work, to combine the best parts of their results.
disable-model-invocation: true
---

<!-- Adapted from pstack's arena skill, by poteto, MIT licensed: see LICENSE. -->

# Best of

Several agents do the same task, blind to each other, and you combine what each result does best. Lead as [[skill:orchestrate]] says, except:

## The call

- Start three agents, or the number the user gives, such as `best-of 5 <task>`, which approves the cost.
- Before the start, say in one line how many agents run, on which model, and that the user can change the number or choose a result themselves.
- Never add agents or a second round yourself.
- Without a number, do a small change or a task with one right answer yourself, and say why.

## Before the start

- Write three to six criteria that a check or a reader can settle. What the user wants the result to follow, such as a style guide, is one too, in the user's order.
- Keep every criterion, even a guide to follow, out of the brief and the material, comments included, unless the user says otherwise. It makes the results alike.
- Write one brief, the same for all but the folder:
  - the user's request, quoted without the criteria in it;
  - an earlier result to start from, if any;
  - what the result must do for its users, never how, and at most a few short rules;
  - that others compete on it, and never to look for their work or start agents;
  - to improve their own result in rounds: try it, fix the worst, repeat.
- Start every agent new, on the same model and in its own folder or Git worktree, even if a thread already has the task.
- Prepare the checks, and try them first. Test what a result does, not its structure. Give the agents only checks of what the brief asks.
- Make the material as hard as real use: long names, missing values.
- Ask for a short report: problems, best parts, what is still weak.

## Judging

- Save every result where no agent writes. Run the checks yourself, and look at each result, not only its report.
- Say for each part, such as a screen, which result does it best, and why.
- Judge an idea apart from its form. One that misses a criterion can still be best.
- When the results solve different problems, stop and tell the user what the brief left open.
- Write each decision to a file at once.

## Combining

- Combine without asking, taking each part from the result that does it best. Pick no overall winner: the result you build on only saves work.
- Bring parts in one at a time, rewritten to fit, and rerun every check after each. Where two clash, the higher criterion decides.
- Leave out a part that makes the whole worse, such as a second way to do one thing.
- Keep one result whole only when best in every part, or when mixing makes it worse.
- Ask the user only when the criteria and checks leave open a choice that changes what they get, unless [[skill:autonomous-mode]] is on.
- If the user wants to choose, combine nothing: show each result's strong and weak parts, and the one you would take.
- Report what came from each, what you left out and why, and the checks' results.
