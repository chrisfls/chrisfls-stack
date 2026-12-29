---
name: arena
description: Use when the user wants several agents to do the same task without seeing each other's work, and one result built from the best parts.
disable-model-invocation: true
---

<!-- Adapted from pstack's arena skill, by poteto, MIT licensed: see LICENSE. "arena" is a temporary name. -->

# Arena

Several agents do the same task, blind to each other. You judge the results and build one from the best parts. Lead as [[skill:orchestrate]] says, with these differences.

## How many

- Start three agents, or the number the user gives, such as "with five", which approves the cost.
- Before the start, say in one line how many agents run, on which model, and that the user can give another number.
- Never add agents or a second round yourself. Once done, say what a second round could still find.
- Without a number, do a small change or a task with one right answer once yourself, and say why.

## Before the start

- Write three to six criteria that a check or a reader can settle. What the user wants the result to match or follow, such as a style guide, is one too, ranked as they rank it.
- Keep every criterion out of the brief and the material, comments included, unless the user says otherwise. It makes the results alike.
  - For a page that follows the brand guide, the brief asks for the page and mentions no guide.
- Write one brief, the same for all but the folder:
  - the user's request, quoted without the criteria in it;
  - an earlier result to start from, if any;
  - what the result must do, never how you would do it;
  - at most a few short rules that leave the solution open;
  - that others compete on the same task, and never to look for their work or start agents;
  - to improve their own result in rounds: try it, fix the worst, repeat.
- Start every agent new, on the same model and in its own folder or Git worktree, even when a thread already works on the task.
- Prepare the checks for every result, and try them first. Test what a result does, not its structure, for they also run on the combined one. Give the agents only checks of what the brief asks.
- Make the material as hard as real use, such as long names and missing values.
- Ask for a short report: the problems found, the parts worth taking and where, and what is still weak.

## Judging

- Before you combine, save every result where no agent writes.
- Run the checks yourself, and look at each result, not only its report. Leave out a failed agent, and say so.
- Judge an idea apart from its form. One that misses a criterion can still be best.
- What all agents did unasked is likely right.
- When the results solve different problems, combine nothing, and tell the user what the brief left open.
- Write each decision to a file at once, before a summary loses it.

## Combining

- Take the best whole result as the base, never an average.
- Bring in the others' parts one at a time, rewritten to fit the base and the criteria, and rerun every check after each.
- Take a part only when it beats what the base has. Where two clash, the higher criterion decides.
- Report the base, what came from which agent and what you left out, each with its reason, and the checks' results.
