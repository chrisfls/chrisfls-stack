---
name: arena
description: Use when the user wants several agents to do the same task without seeing each other's work, and one result built from the best parts.
disable-model-invocation: true
---

<!-- Adapted from pstack's arena skill, by poteto, MIT licensed: see LICENSE. "arena" is a temporary name. -->

# Arena

Several agents do the same task, blind to each other. You judge their results and build one from the best parts. It works for anything that has many good answers, such as a design, a plan, code or a text. Lead the agents as [[skill:orchestrate]] says, with these differences.

## How many

- Start three agents, or the number the user gives, such as "with five". That number approves the cost.
- Before the start, tell the user in one line how many agents run, on which model, and that they can give another number.
- Never add agents or a second round yourself. Once done, say what a second round against the combined result, on harder material, could still find.
- When your harness runs fewer agents at once, start the rest as places free up, with the same brief.
- When the task has one right answer or is a small change, and the user gave no number, do it once yourself and say why.

## Before the start

- Write one brief, the same for all but the folder:
  - the user's request, quoted, and the result to beat, if there is one;
  - three to six criteria that a check or a reader can settle;
  - that others do the same task, and never to look for their work or start agents;
  - not how you would do it, or the results come out alike.
- Start every agent new and with the same model, even when a thread already works on the task.
- Give each agent its own folder, a Git worktree for code. Nobody changes the shared material.
- Prepare the checks that every result goes through, and try them first. Check what a result does, not its inner names or structure, because the checks must also run on the combined result.
- Make the material as hard as real use, such as long names, many items and missing values. An easy sample hides problems.
- Ask for a short report of one shape: the problems found, the parts worth taking and where each is, what was tried and undone, and what is still weak.

## Judging

- Save every result where no agent writes, such as in a commit, before you combine.
- Run the checks yourself, and look at each result, not only at its report. Go on without an agent that failed, and say so.
- What all agents did on their own, without the brief asking, is the strongest sign that it is right.
- When the results solve different problems, the brief was unclear. Combine nothing, and tell the user what it left open.
- Write each decision to a file as you make it, because a summary of the conversation would lose it.

## Combining

- Take the best whole result as the base. Never average the results.
- Bring in the others' parts one at a time, each rewritten to fit the base, and run every check again after each.
- Take a part only when it beats what the base has. Where two parts clash, choose one.
- Report the base and why, what came from which agent and why, what you left out and why, and what the checks show.
