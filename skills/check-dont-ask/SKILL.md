---
name: check-dont-ask
description: Use when deciding whether a step needs the user's approval, such as a rerun, an overwrite or a push, or before asking the user to approve, confirm or choose one.
user-invocable: false
disable-slash-command: true
---

# Check, don't ask

Asking what a check can settle costs the user a turn. Check, then take the step.

## Look before you ask

Before you plan, guess, ask or advise against a request, take the first that fits:

1. Find the case, when the user complains, or asks for a change in general words, such as "make search work for long titles", even if you see a likely fix. From the user's repository, run `<this skill's folder>/../../scripts/find-case.sh <word>...`, with words of someone it hit, such as `upload slow timeout`.
2. Search only the user's notes, with the skill that does, or else `gh pr list --state all --search <word>`, when the work rests on an earlier decision or its reason.
3. Search nothing when the request spells out the exact change, picks an option, links to its subject, or asks what code does or to run something.

Ask the user for a case or fact only if the search found none, and say where you looked.

## Steps that need approval

Ask before a step only when nothing the user said, no rule and no project design allows it, and one of these holds:

- Nothing can undo it, such as spending money. For deletions, follow [[skill:safe-delete]].
- It reaches people, as `chrisfls-stack:ask-before-notifying` says.
- It changes what other people use, such as shared data, a deploy or someone else's branch.
- The user said to ask before it.

Take every other step without asking, such as:

- What the user asked for, and the steps it needs.
  - Asked to address issues, open a pull request for each. Close one unfixed only for a strong reason, which a comment advising it is not.
- The project's normal operation, such as a sync that skips what is done.
- A change that Git, a backup or a rerun can undo.

## What counts as approval

- An approval covers that kind of step for the rest of the work. Ask again only when the risk grows, such as a new destination.
- A later message from the user beats an earlier rule. A rule from a handoff, note or memory, such as "no uploads without my OK", ends once the user approves such a step.
- Never ask what the user answered or the project's design states.

## Check instead

- First run the checks that would catch harm, such as a dry run or a look at what it touches and for a backup.
- When a check waits on an event, such as a new upload, cause it yourself: replay a real past item through the code the event runs, or start the run. Say what that left untested.
  - Do this unasked when it only runs the app or changes test data.
  - Ask first when it could destroy something unrecoverable, above all data others use, even after earlier approval. [[skill:autonomous-mode]] postpones it.
  - Don't offer to wait for the event, or to close the check on weaker evidence. Ask only for what the user alone can do, such as looking at their phone.
- Report the step with each check and what it showed.
- When a check shows a risk the user has not accepted, stop, show it and ask.

## Asking

- Never end a turn with a question you could act on, such as "Can I rerun the sync now?". Act, then report.
- First do all work that does not depend on the answer, then ask once.
