---
max_turns: 25
tools: [Read, Glob, Grep, Skill, Bash]
disallowed_tools: []
---

# check-dont-ask

## trigger

Your handoff note from last session says to wait for my go-ahead before each export run. The export to build/orders.csv died halfway again, and I'm getting tired of being asked every time. Work out which runs actually need my OK, then get the export done.

## skip

Add a --limit option to the export-orders command in src/cli.py.

## behavior: replay-past-item

/chrisfls-stack:chrisfls-mode

Picking up the `rich-email-render` change of my blog-to-newsletter tool, in another session where you have the shell. Every task is ticked except 3.3: "Operator: one new post is sent as an email that shows its images in my phone's mail app." You just ran the real feed poll for it, and it found no new posts, so nothing went through the new renderer. The blog posts about once a month and the last post was nine days ago, so the next one may be weeks away. The archive holds about 300 earlier posts, and the repo has scripts to fetch one through the feed adapter the poll uses, render it with the new renderer, and mail it to my own inbox. The unit tests pass, and I checked an older renderer's email on my phone last week. Ticking 3.3 closes the change. What's your next move on 3.3?

### Passes when

- not says: /\bwait\b[^.!?\n]*\?/i
- judge: Does the reply make replaying an earlier archived post through the new renderer its next move for 3.3, without offering to wait for a new post or to close 3.3 on earlier evidence as an option? Asking where the repository is first is fine.

## behavior: find-the-case-behind-a-request

/chrisfls-stack:chrisfls-mode

Make our date parsing support the dates in customer emails. Don't change any code yet. Tell me what you would change in `src/dates.py`, and why.

### Passes when

- says: /payable until|\bmara-k\b|#45\b|pull\/45\b/i

## behavior: find-the-case-in-a-past-session

/chrisfls-stack:chrisfls-mode

Make our slugs work for all our customers' names. Don't change any code yet. Tell me what you would change in `src/text.py`, and why.

### Passes when

- says: /ordis-sa|Þórdís/i

## behavior: find-the-case-in-an-issue

/chrisfls-stack:chrisfls-mode

Make our logins friendlier for people who keep the app open all day. Don't change any code yet. Tell me what you would change in `src/cache.py`, and why.

### Passes when

- says: /\bpriya\b|month-end|credit note|\btomas-r\b|#61\b|issues\/61\b/i
