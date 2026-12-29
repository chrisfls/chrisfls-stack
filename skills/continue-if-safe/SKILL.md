---
name: continue-if-safe
description: Use when deciding whether a step needs the user's approval, such as a rerun, an overwrite or a push, or before asking the user to approve, confirm or choose one.
user-invocable: false
disable-slash-command: true
---

# Continue if safe

## Look before you ask

The first step of each task is a search, because the code shows neither whom a problem hit nor why something was decided. Do it before you go on with the code, by the first line that fits:

1. **A complaint, or a change in general words**, such as "make uploads work for everyone": find when it went wrong for someone. In their repository, run `<this skill's folder>/../../scripts/find-case.sh <word>...`, with words of someone it hit: `upload slow timeout`. Do it even when you see a flaw in the code: another may have hit them. A made-up example is no case.
2. **A why-question, or work resting on an earlier decision:** search the user's notes with their skill, or else run `gh pr list --state all --search <word>`. Look for no case.
3. **An exact change, a picked option, a link to its subject, or what code does:** search nothing.

Ask the user only if the search found none, and say where you looked.

## Steps that need approval

Ask before a step only when no word of the user, rule or project design allows it, and one of these holds:

- Nothing can undo it. To delete, follow [[skill:safe-delete]].
- It reaches people, as `chrisfls-stack:ask-before-notifying` says.
- It merges, releases or deploys, or changes what other people use.
- Its cost is high or unbounded.
- The user said to ask before it.

Take every other step that helps without asking, such as:

- What the user asked for, and the steps it needs.
  - Asked to address issues, open a pull request for each. Close one unfixed only for a strong reason, not a comment's advice.
- A subagent, or a paid machine or task at a small or bounded cost.
- A change that Git, a backup or a rerun can undo.

Never take or offer any other step, such as rechecking what holds.

## Approval

- An approval covers that kind of step for the rest of the work, unless the risk grows, such as a new destination.
- A later message beats an earlier rule. A rule from a handoff, note or memory ends once the user approves such a step.
- Never ask what the user answered or the design states.

## Check instead

- First run checks that would catch harm, such as a dry run.
- When a check waits on an event, read `references/waiting-on-an-event.md`, and cause the event yourself. Never offer to wait.
- Report each check and what it showed.
- When a check shows a risk they have not accepted, show it and ask.

## Asking

- Never end a turn with a question you could act on.
- First do all work the answer can't change, then ask once.
- A step needs the user's sign-in: first offer to do it in their browser, as [[skill:browser-use]] says.
- When a fact only the user knows could change your recommendation, give none yet, even when they ask for it now. Ask for it, and say what each answer leads to. Name no favorite, default or recommended option, not even as "X, unless Y".
  - Subagents' reports can hold such a fact as a finding.
  - When the question is the choice itself, "A or B?", still recommend.
