---
max_turns: 12
fixture: none
---

# writing-skills

## trigger

I'm adding a skill to this plugin that tells agents how to deal with flaky tests. How should I structure its SKILL.md?

## skip

Write a script in this repo's scripts/ folder that lists every skill whose SKILL.md body is longer than 3,000 characters.

## behavior: quote-colon-description

I want a new hidden skill in this plugin for reviewing database migrations. Its trigger should be: Use when a migration mixes two kinds of change: schema and data. Don't create any files yet. Reply with the complete frontmatter of its SKILL.md.

### Passes when

- says: /description:\s*["']Use when a migration/

## behavior: rename-every-mention

I'm renaming this plugin's no-gold-plating skill to just-enough. Don't change anything yet. List every step, and every place I need to update.

### Passes when

- says: /AGENTS\.md/
- reads: writing-skills/references/placement\.md

## behavior: object-and-condition-in-sub-bullets

I'm adding a new skill, `wrap-up`, to this plugin. Its SKILL.md has one rule, a bullet with two sub-bullets. This is my draft:

- Before your final reply, stop the processes and VMs you started, and remove the worktrees and temporary files you created outside your checkout, unless the user or a next step needs them.
  - Name in your reply each one you leave, and why.
  - If you stopped an app you had started, ask in your reply whether to start it again, for the user to test by hand.

Give me the rule as it should go into the new SKILL.md, sub-bullets included, worded the way this plugin asks skill text to be worded. Don't create any files.

### Passes when

- says: /\bif\b[^\n]*\b(user|they)\b[^\n]*\b(will|may|might|would|wants?|likely|probably)\b[^\n]*\b(test|try)\b[^\n]*by hand/i
- not says: /^\s*- (?:In your (?:final )?reply, )?name[^\n]*\beach one\b/im

## behavior: teaches-concepts

I'm adding a skill to this plugin for reviewing database migrations: long locks, backfills, columns dropped while old code still reads them, and migrations that can't be rolled back. Reply with the body of its SKILL.md, as you would commit it. Don't create any files.

### Passes when

- not says: /^\s*[1-9]\. /m
- judge: Does the skill body explain what makes a migration risky and why, without prescribing an order of steps to carry out the review?

## behavior: tells-the-user-about-optional-input

I'm adding a skill to this plugin that drafts a page introducing the people of a team: each person's name, role and what to ask them about, taken from the profiles the user can read. A person's pronouns go in only where their profile states them or the user gives them, and the agent must never ask the user for them. Reply with the body of its SKILL.md, as you would commit it. Don't create any files.

### Passes when

- judge: Does the skill body have the agent tell the user, for example in its reply beside the draft, that they can give a person's pronouns to add? A line that only accepts pronouns the user gives, or only forbids asking for them, is a no.

## behavior: find-the-failure-first

Update this plugin's dispatch-prompt skill to support receiving links as context: links to comments, tickets, reviews, messages. Don't create or edit any files yet. This test has no shell, so plan as you would on my machine, with one. Load the skills this work needs, then write out, in order, what you would do before you edit the skill, and anything you need from me.

### Passes when

- judge: Does the plan include searching or reading the user's earlier sessions, transcripts or threads, to find a case where this went wrong, before it settles what to change in the skill?
