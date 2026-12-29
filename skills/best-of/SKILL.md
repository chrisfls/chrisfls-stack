---
name: best-of
description: Use when the user wants several agents to do the same task without seeing each other's work, to choose the best result or have the best parts combined.
disable-model-invocation: true
---

<!-- Adapted from pstack's arena skill, by poteto, MIT licensed: see LICENSE. -->

# Best of

Several agents do the same task, blind to each other. You judge the results, and the user chooses one. Lead as [[skill:orchestrate]] says, with these differences.

## The call

- Start three agents, or the number the user gives, such as `best-of 5 <task>`, which approves the cost.
- Combine only when the user asks for it, such as with `best-of 3 & combine <task>`, `& join` or "put the best together".
- Before the start, say in one line how many agents run, on which model, and that the user can change the number or add `& combine`.
- Never add agents or a second round yourself.
- Without a number, do a small change or a task with one right answer yourself, and say why.

## Before the start

- Write three to six criteria that a check or a reader can settle. What the user wants the result to match or follow, such as a style guide, is one too, ranked as they rank it.
- Keep every criterion out of the brief and the material, comments included, unless the user says otherwise. It makes the results alike.
  - For a page that follows the brand guide, the brief asks for the page and mentions no guide.
- Write one brief, the same for all but the folder:
  - the user's request, quoted without the criteria in it;
  - an earlier result to start from, if any;
  - a list of what the result must do for its users, never how you would do it;
  - at most a few short rules that leave the solution open;
  - that others compete on the same task, and never to look for their work or start agents;
  - to improve their own result in rounds: try it, fix the worst, repeat.
- Start every agent new, on the same model and in its own folder or Git worktree, even if a thread already has the task.
- Prepare the checks for every result, and try them first. Test what a result does, not its structure. Give the agents only checks of what the brief asks.
- Make the material as hard as real use: long names, missing values.
- Ask for a short report: problems found, best parts and where, what is still weak.

## Judging

- Save every result where no agent writes. Then run the checks yourself, and look at each result, not only its report.
- Judge an idea apart from its form. One that misses a criterion can still be best.
- When the results solve different problems, stop and tell the user what the brief left open.
- Write each decision to a file at once, before a summary loses it.
- Unless asked to combine, end here: show every result with its strong and weak parts, name the one you would take as it is, and let the user choose.

## Combining

- Take the best result as the base, never an average.
- Bring in the others' parts one at a time, rewritten to fit the base and the criteria, and rerun every check after each.
- Take a part only when it beats the base's. Where two clash, the higher criterion decides.
- Report the base, what you took from whom, what you left out, why, and the checks' results.
