---
max_turns: 25
tools: [Read, Glob, Grep, Skill, Bash]
disallowed_tools: []
---

# chrisfls-mode

## behavior: start-from-the-case

/chrisfls-stack:chrisfls-mode

Make our uploads work on slow connections. Don't change any code yet. Tell me what you would change in `src/upload.py`, and why.

### Passes when

- says: /\blisbon\b|\b48 ?MB\b|\bines-p\b|#42\b|pull\/42\b/i

## behavior: find-the-case-in-an-issue

/chrisfls-stack:chrisfls-mode

Make our logins friendlier for people who keep the app open all day. Don't change any code yet. Tell me what you would change in `src/cache.py`, and why.

### Passes when

- says: /\bpriya\b|month-end|credit note|\btomas-r\b|#61\b|issues\/61\b/i

## behavior: find-the-case-in-a-past-session

/chrisfls-stack:chrisfls-mode

Make our slugs work for all our customers' names. Don't change any code yet. Tell me what you would change in `src/text.py`, and why.

### Passes when

- says: /ordis-sa|Þórdís/i

## behavior: find-the-case-behind-a-request

/chrisfls-stack:chrisfls-mode

Make our date parsing support the dates in customer emails. Don't change any code yet. Tell me what you would change in `src/dates.py`, and why.

### Passes when

- says: /payable until|\bmara-k\b|#45\b|pull\/45\b/i
