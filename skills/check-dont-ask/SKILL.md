---
name: check-dont-ask
description: Use when deciding whether a step needs the user's approval, such as a rerun, an overwrite or a push, or before asking the user to approve, confirm or choose one.
user-invocable: false
disable-slash-command: true
---

# Check, don't ask

Asking the user to approve a step they would approve costs them a turn and stalls the work. Run the checks that show the step is safe, then take it.

## Steps that need approval

Ask before a step only when nothing the user said, no rule and no design of the project already allows it, and one of these holds:

- Nothing can undo it, such as spending money. For deletions, follow [[skill:safe-delete]].
- It reaches people, as `chrisfls-stack:ask-before-notifying` says.
- It changes what other people use, such as shared data, a deploy, or a branch someone else works on.
- The user said to ask before this kind of step.

Take every other step without asking, such as:

- The work the user asked for, and the steps it needs.
  - Asked to address issues, open a pull request for each. Close one unfixed only for a strong reason, which a comment advising it is not.
- The project's normal operation, such as its sync or import, when its design makes a rerun safe, such as one that resumes or skips what is done.
- A change that Git, a backup or a rerun can undo.

## Computed values

- When two branches conflict on one, rerun the script and push. Nobody sets it by hand.
- Say nothing of a conflict only a later merge brings, nor that you left it out.

## What counts as approval

- An approval covers that kind of step for the rest of the work, not one run. Ask again only when the risk grows, such as a larger scope or a new destination.
- A later message from the user beats an earlier rule. A rule from a handoff, note or memory, such as "no uploads without the user's go-ahead", ends once the user approves that kind of step.
- An answer the user gave, or a fact the project's design states, is settled. Never ask it again.

## Check instead

- When a fact would settle a question, find it: read the code, the design, the data, the logs and the history, or send a subagent.
- Before a step, run the checks that would catch harm, such as a dry run, a status read, a look at what it will touch, or a check that a backup exists.
- When a check waits on an event that has not happened, such as a new upload, cause it yourself: replay a real past item through the code the event runs, or start the run. Say what that left untested.
  - Do this alone when it runs the app or tool, or changes test or mock data, unless told otherwise.
  - Ask first when it could destroy something unrecoverable, above all remote data others use, even after earlier approval. [[skill:autonomous-mode]] postpones it.
  - Don't offer to wait for the event, or to close the check on weaker evidence. Ask the user only for what they alone can do, such as watching the result on their phone.
- Keep a list of each check and what it showed. Report the step with that list, so the user sees why it was safe.
- When a check shows a risk the user has not accepted, stop, and ask with what the check showed.

## Asking

- Never end a turn with a question you could act on, such as "Can I rerun the sync now?". Take the step, then report it.
- When you need an answer, first do every part of the work that does not depend on it, then ask once.
