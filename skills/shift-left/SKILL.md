---
name: shift-left
description: Use when an agent repeats a mistake that a project's code, the user's config, a check or the agent stack should prevent, such as when the user corrects it, asks to catch it earlier, or asks which mistakes agents repeat.
user-invocable: false
disable-slash-command: true
---

<!-- Adapted from pstack's correct skill, by poteto, MIT licensed: see LICENSE. -->

# Shift left

Move the check for a repeated mistake as far left as it can go: to the earliest point where it runs before the mistake lands, and where a fix costs least. Assume that the next agent reads only the skills it loads, copies the nearest example, and takes the shortest path.

## Before the fix

- Fix the mistake at hand.
- When a rule already covered it, check that the harness delivered the rule, with the canary check in [[skill:harnesses]]. A rule that never loaded is a delivery fault, not prose that failed.
- Group the mistakes into classes. A correction the user just made is a class. In a sweep, a class counts once it has happened twice.

## Choose the destination

Find the place whose file or code would have to change to prevent the mistake. A project's own code and instructions belong to that project, even when the user says "the stack". Then read only that place's reference:

- A project's code, such as its tests, types or lint: `references/project-code.md`.
- The user's own config, such as instruction files, settings or preferences: `references/user-config.md`.
- A check that a linter, permission, script or hook would run: `references/checks.md`.
- The agent stack's skills, or the plugin that ships them: `references/agent-stack.md`.

When a project's code already holds the pattern, ratchet it, all three parts: a CI lint that bans it, a checked-in ignore list of the existing hits that may only shrink, and a throwaway migration skill, deleted once the list is empty. `references/project-code.md` says how.

Then pick the level, highest first, within that destination:

1. Remove the cause: a skill that steers agents wrong, a copy that drifted from its source, a stale example, two rules that share a concern.
2. Sharpen the rule that covers the mistake, or get it to the agent at the right moment: a clearer line, a better trigger, a shorter skill around it.
3. Write a new rule, only when none covers the mistake, in the file that owns the concern.
4. Block it with a check, only for a strong reason, and only after a sharpened rule failed again. `references/checks.md` says when.

A delivered rule that covered the mistake was unclear, buried or read too late, so try level 2 first.

## Before you write a line

- Prose is the weakest check. Before a new sentence, ask whether a check that runs could hold the line.
- Name who acts, on what and when, and write the object out.
- Quote the request that led to the mistake, in the words of its session, so that a test can replay it.
- Name the past mistake that a new check must fail on.
- Name each rule the change makes obsolete, so that it can be deleted.

## Report

Reply with each class, its destination, its level, and the URL of its issue, pull request or change.
