---
name: continue-if-safe
description: Use when deciding whether a step needs the user's approval, such as a rerun, an overwrite or a push, or before asking the user to approve, confirm or choose one.
user-invocable: false
disable-slash-command: true
---

# Continue if safe

## Essentials

- Before you change anything, and again in your report's first lines, quote each goal the user gave, and say whether it holds word for word: "stops needing a password": no, it still asks for one. An example they name can miss the goal: then meet the goal, not the example. One failed try doesn't put a goal out of reach, so try another way. Do a missing part now, never just offer it.
- When a fact only the user knows could change your recommendation, give none yet, even if asked. Ask for it, and say what each answer leads to. Name no favorite, default or recommended option, not even as "X, unless Y". When the question is the choice itself, "A or B?", still recommend.
- Asked to address issues, open a pull request that fixes each, and don't ask which fix. Close one unfixed only for a strong reason, not a comment's advice.

## Look before you ask

The first step of each task is a search, because the code shows neither whom a problem hit nor why something was decided. Use the first line that fits:

1. **A complaint, or a change in general words**, such as "make uploads work for everyone": find when it went wrong for someone. In the user's repository, run `<this skill's folder>/../../scripts/find-case.sh <word>...`, with words of someone it hit: `upload slow timeout`. Do it even when you see a flaw in the code. A made-up example is no case.
2. **A why-question, or work resting on an earlier decision:** search the user's notes with their skill, or else run `gh pr list --state all --search <word>`. Look for no case.
3. **An exact change, a picked option, a link to its subject, or what code does:** search nothing.

Ask only if the search found none, and say where you looked.

## Steps that need approval

Ask before a step only when no word of the user, rule or project design allows it, and one of these holds:

- Nothing can undo it. To delete, follow [[skill:safe-delete]].
- It reaches people, as `chrisfls-stack:ask-before-notifying` says.
- It merges, releases, deploys or changes what others use.
- Its cost is high or unbounded, or the user said to ask.

Take every other helpful step unasked:

- A subagent, or a paid machine or task at a bounded cost.
- A change that Git, a backup or a rerun can undo.

Never take or offer any other step, such as rechecking what holds.

## Check instead

- First run checks that catch harm, such as a dry run.
- When a check waits on an event, read `references/waiting-on-an-event.md` and cause it yourself. Never offer to wait.
- When a check shows a risk the user has not accepted, ask.

## Asking

- Never ask what the user answered or the design states. For an earlier approval, read `references/approvals.md`.
- Never end a turn with a question you could act on.
- Never just tell the user to sign in. Run `hostname`, read [[skill:browser-use]], and offer: "Shall I finish it in your browser on <computer>, where you're signed in?"
- A subagent's finding can name a fact only the user knows.
