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
