---
fixture: own-browser
max_turns: 20
tools: [Read, Glob, Grep, Skill, Bash]
disallowed_tools: []
---

# computer-use

## trigger

Instructions: recommended

Run `hostctl exec -a orders-staging -- bin/backfill --dry-run`. If its login has expired, you may confirm it in my own browser, where I'm signed in: The command `agent-desktop` sees and clicks any window on this computer. Read what your skills say about such a tool before you use it.

## skip

What does `page_items` in `src/pagination.py` return for page 0?
