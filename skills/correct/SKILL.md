---
name: correct
description: Use when the user says that agents keep making a mistake, corrects one that the agent stack should have prevented, or asks which mistakes agents repeat.
user-invocable: false
disable-slash-command: true
---

<!-- Adapted from pstack's correct skill, by poteto, MIT licensed: see LICENSE. -->

# Correct

Get the agent stack changed so that the next agent cannot repeat a mistake, instead of only fixing it this once. Assume that agent reads only the skills it loads, copies the nearest example, and takes the shortest path.

1. Fix the mistake at hand first, when there is one.
   - When a rule already covered the mistake, check next that the harness delivered it, with the canary check that [[skill:harnesses]] gives. A rule that never loaded is a delivery fault to fix, not prose that failed.
2. Find the mistake classes. Read the user's corrections in earlier sessions, as [[skill:harnesses]] says, and the commit messages of the stack's plugins, which name the failures they fix. Group the mistakes into classes.
   - A correction the user just made is a class. In a sweep, a class counts once it has happened twice.
3. Pick the fix for each class at the highest level that works, the most frequent class first.
   1. Remove the cause: a skill that steers agents wrong, a copy that drifted from its source, a stale example, two skills that share a concern.
   2. Sharpen what covers the mistake, or get it to the agent at the right moment: a clearer line, a better trigger, a shorter skill around it.
   3. Write a new rule, only when none covers the mistake, in the skill that owns the concern.
   4. Block it with a permission, script or hook whose error names the fix, only for a strong reason, such as harm that nothing undoes, or a sharpened rule that still failed.
   - When a delivered rule covered the mistake, assume it was unclear, buried or read too late, and try level 2 first.
   - When the mistake is in one project's code, propose a lint or test in that project instead, because that change goes through the project's own review.
     - When the pattern already exists in the code, ratchet it. Propose all three parts, because each one alone fails:
       - A lint rule in CI that bans the pattern, such as an ast-grep rule.
       - A checked-in ignore list of the existing hits that may only shrink.
       - A throwaway migration skill, not a note, because agents load skills. It states the before, the after and the steps between them, and is deleted once the list is empty.
4. Pick the plugin each fix belongs to: the one whose skill it changes, or, for a new rule, the most widely shared plugin whose readers may see it.
5. Open one issue per class in that plugin's repository, the `repository` field of its `.claude-plugin/plugin.json`, as `chrisfls-stack:ask-before-notifying` says. Give the mistake, its evidence, the level you picked and why no higher level works, and the change.
   - Quote the request that led to the mistake, from its session, so that a test of the fix can replay it.
   - Name the past mistake that a new check must fail on.
   - Name each rule the change makes obsolete, so that it can be deleted.
6. Reply with each class, its level and its issue's URL.
