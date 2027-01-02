---
name: best-of
description: Use when the user wants several agents to do the same task without seeing each other's work, to combine the best parts of their results.
disable-model-invocation: true
---

<!-- Adapted from pstack's arena, by poteto, MIT licensed: see LICENSE. -->

# Best of

Several agents do one task, blind to each other, and you combine the best of each. Lead as [[skill:orchestrate]] says, except:

## The call

The request says which kind it is:

- **Do** what has a known shape, such as "write a deploy guide" or a fix: two agents, as below. Never add agents or rounds.
- **Improve** what exists, or **explore** what could take many forms, such as "a new design" or "how should we organize this?": first read `references/improve-and-explore.md`, which changes these rules.

`best-of 4` sets and approves four agents. For rounds, `4x4` or `x3`, read `references/rounds.md`.

First say in one line how you read the request, how many agents run, on which model, and that the user can change the number or choose a result themselves.

## Before the start

- Write three to six criteria that a check or a reader can settle, with what the user wants followed, such as a style guide, in their order.
- Keep every criterion, even such a guide, out of the brief and the material, comments included, unless the user says otherwise. It makes results alike.
- Write one brief, the same for all but the folder:
  - the user's request word for word, without the criteria in it;
  - any earlier result to start from;
  - what it must do for its users, never how, and a few short rules at most;
  - that others compete on it, and never to look for their work or start agents;
  - to improve their own result: try it, fix the worst, repeat.
- Start new agents, on one model, each in its own folder or worktree, even if a thread has the task.
- Prepare and try the checks first. Test what a result does, not its structure. Give agents only checks of what the brief asks.
- Make the material as hard as real use: long names, missing values.
- Ask for a short report: problems, best parts, weak points.

## Judging

- Save each result where no agent writes. Run the checks yourself, and look at each result, not only its report.
- Say which result is strongest as a whole, which does each part best, and why.
- Judge an idea apart from its form. One that misses a criterion can be best.
- When the results solve different problems, stop and say what the brief left open.
- Write each decision to a file.

## Combining

- Combine without asking: build on the strongest result, and take each part from the best at it.
- Add one part at a time, rewritten to fit, then rerun every check. Where two clash, the higher criterion decides.
- Leave out what hurts the whole, such as a second way to do one thing.
- Compare the mix with the untouched strongest result, and deliver that one if the mix is no better.
- Ask only when the criteria leave open a choice that changes what the user gets, unless [[skill:autonomous-mode]] is on.
- If the user wants to choose, combine nothing: show each one's strong and weak parts, and your pick.
- Report what came from each, what stayed out and why, and the checks.
