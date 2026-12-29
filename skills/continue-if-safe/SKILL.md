---
name: continue-if-safe
description: Use when deciding whether a step needs the user's approval, such as a rerun, an overwrite or a push, or before asking the user to approve, confirm or choose one.
user-invocable: false
disable-slash-command: true
---

# Continue if safe

A needless question costs the user a turn.

## Look before you ask

Before you plan, guess, ask or advise against a request, take the first that fits:

1. Find the case, when the user complains, or asks for a change in general words, even if you see a likely fix. From the user's repository, run `<this skill's folder>/../../scripts/find-case.sh <word>...`, with words of someone it hit, such as `upload slow timeout`.
2. Search only the user's notes, with the skill that does, or else `gh pr list --state all --search <word>`, when the work rests on an earlier decision or its reason.
3. Search nothing when the request spells out the exact change, picks an option, links to its subject, or asks what code does or to run something.

Ask the user for a case or fact only if the search found none, and say where you looked.

## Steps that need approval

Ask before a step only when nothing the user said, no rule and no project design allows it, and one of these holds:

- Nothing can undo it. For deletions, follow [[skill:safe-delete]].
- It reaches people, as `chrisfls-stack:ask-before-notifying` says.
- It merges, releases or deploys, or changes what other people use, such as shared data or someone else's branch.
- It costs a lot, or nothing bounds its cost.
- The user said to ask before it.

Take every other step without asking when it moves the work forward, settles a doubt or removes a block, such as:

- What the user asked for, and the steps it needs.
  - Asked to address issues, open a pull request for each. Close one unfixed only for a strong reason, which a comment advising it is not.
- A subagent, or a paid machine or task whose cost is small or bounded.
- The project's normal operation, such as a sync.
- A change that Git, a backup or a rerun can undo.

Never take or offer a step that does none of these, such as one more check of what already holds.

## What counts as approval

- An approval covers that kind of step for the rest of the work. Ask again only when the risk grows, such as a new destination.
- A later message from the user beats an earlier rule. A rule from a handoff, note or memory ends once the user approves such a step.
- Never ask what the user answered or the project's design states.

## Check instead

- First run the checks that would catch harm, such as a dry run or a look for a backup.
- When a check waits on an event, such as a new upload, read `references/waiting-on-an-event.md`, and cause the event yourself.
- Report the step, each check and what it showed.
- When a check shows a risk the user has not accepted, stop, show it and ask.

## Asking

- Never end a turn with a question you could act on.
- First do all work that does not depend on the answer, then ask once.
- When a question's answer could change your recommendation, ask it instead of recommending. Name no favorite, not even "X, unless Y", and mark no option as recommended.
  - Look for such questions in subagents' reports, written as findings.
