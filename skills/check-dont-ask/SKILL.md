---
name: check-dont-ask
description: Use when deciding whether a step needs the user's approval, such as a rerun, an overwrite or a push, or before asking the user to approve, confirm or choose one.
user-invocable: false
disable-slash-command: true
---

# Check, don't ask

Asking the user what a check can settle costs them a turn. Run the check, then take the step.

## Look before you ask

A request, even for a feature, often reacts to something recent. Unless it leaves nothing to decide, such as a rename, find that case before you plan, guess, ask or advise against it:

- From the user's repository, run `<this skill's folder>/../../scripts/find-case.sh <word>...`, with words of someone hit by the problem, such as `upload slow timeout`. It prints comments, and what the user typed in past sessions. If none fits, search tickets, messages, logs and, as [[skill:harnesses]] says, other sessions.
- Open your plan or reply with the case, quoted with its date or link, and solve it first.
- Ask the user for a case or a fact only if all this came up empty, and say where you looked.

## Steps that need approval

Ask before a step only when nothing the user said, no rule and no project design allows it, and one of these holds:

- Nothing can undo it, such as spending money. For deletions, follow [[skill:safe-delete]].
- It reaches people, as `chrisfls-stack:ask-before-notifying` says.
- It changes what other people use, such as shared data, a deploy or someone else's branch.
- The user said to ask before it.

Take every other step without asking, such as:

- The work the user asked for, and the steps it needs.
- The project's normal operation, such as a sync that skips what is done.
- A change that Git, a backup or a rerun can undo.

## What counts as approval

- An approval covers that kind of step for the rest of the work, not one run. Ask again only when the risk grows, such as a new destination.
- A later message from the user beats an earlier rule. A rule from a handoff, note or memory, such as "no uploads without my OK", ends once the user approves such a step.
- Never ask again what the user answered or the project's design states.

## Check instead

- Before a step, run the checks that would catch harm, such as a dry run, or a look at what it will touch and whether a backup exists.
- When a check waits on an event, such as a new upload, cause it yourself: replay a real past item through the code the event runs, or start the run. Say what that left untested.
  - Do this unasked when it only runs the app or changes test or mock data.
  - Ask first when it could destroy something unrecoverable, above all remote data others use, even after earlier approval. [[skill:autonomous-mode]] postpones it.
  - Don't offer to wait for the event, or to close the check on weaker evidence. Ask the user only for what they alone can do, such as looking at their phone.
- Report the step with each check and what it showed.
- When a check shows a risk the user has not accepted, stop and ask, with what it showed.

## Asking

- Never end a turn with a question you could act on, such as "Can I rerun the sync now?". Act, then report.
- When you need an answer, first do all work that does not depend on it, then ask once.
