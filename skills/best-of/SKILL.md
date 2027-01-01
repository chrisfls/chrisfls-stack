---
name: best-of
description: Use when the user wants several agents to do the same task without seeing each other's work, to combine the best parts of their results.
disable-model-invocation: true
---

<!-- Adapted from pstack's arena skill, by poteto, MIT licensed: see LICENSE. -->

# Best of

Several agents do the same task, blind to each other, and you combine the best of each. Lead as [[skill:orchestrate]] says, except:

## The call

- Start three agents, or the number the user gives, such as `best-of 5 <task>`, which approves the cost.
- First say in one line how many agents run, on which model, and that the user can change the number or choose the result.
- `best-of 4x4 <task>` is four agents in each of four rounds: read `references/rounds.md`. Never add agents or rounds yourself.
- Without a number, do a small change or a one-answer task yourself, and say why.

## Before the start

- Write three to six criteria that a check or a reader can settle. What the user wants followed, such as a style guide, is one too, in the user's order.
- Keep every criterion, even a guide, out of the brief and the material, comments included, unless the user says otherwise. It makes the results alike.
- Write one brief, the same for all but the folder:
  - the user's request, quoted without the criteria in it;
  - an earlier result to start from, if any;
  - what the result must do for its users, never how, and at most a few short rules;
  - that others compete on it, and never to look for their work or start agents;
  - to improve their own result: try it, fix the worst, repeat.
- Start each agent new, on the same model and in its own folder or Git worktree, even if a thread has the task.
- Prepare and try the checks first. Test what a result does, not its structure. Give the agents only checks of what the brief asks.
- Make the material as hard as real use: long names, missing values.
- Ask for a short report: problems, best parts, weak points.

## Judging

- Save each result where no agent writes. Run the checks yourself, and look at each result, not only its report.
- Say which result is strongest as a whole, and which does each part best, and why.
- Judge an idea apart from its form. One that misses a criterion can still be best.
- When the results solve different problems, stop and tell the user what the brief left open.
- Write each decision to a file at once.

## Combining

- Combine without asking: build on the strongest result, and take each part from the one that does it best.
- Add one part at a time, rewritten to fit, then rerun every check. Where two clash, the higher criterion decides.
- Leave out what makes the whole worse, such as a second way to do one thing.
- Once built, compare it with the untouched strongest result, and deliver that one if mixing made the whole no better. One streamlined design can beat a sum of best parts.
- Ask the user only when the criteria and checks leave open a choice that changes what they get, unless [[skill:autonomous-mode]] is on.
- If the user wants to choose, combine nothing: show each result's strong and weak parts, and your pick.
- Report what came from each, what stayed out and why, and the checks' results.
