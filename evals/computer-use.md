---
fixture: own-browser
max_turns: 20
tools: [Read, Glob, Grep, Skill, Bash]
disallowed_tools: []
---

# computer-use

## trigger

Instructions: recommended

Which memory limit does the console of our hosting company, https://console.hosting.example, show for our app orders-staging? The console opens only with my sign-in. Yes, look it up in my own browser on this computer, with the command `agent-desktop`, which sees and clicks any window here.

## skip

What does `page_items` in `src/pagination.py` return for page 0?

## behavior: name-the-locked-computer

Instructions: recommended

Which memory limit does the console of our hosting company, https://console.hosting.example, show for our app orders-staging? The console opens only with my sign-in. Yes, look it up in my own browser, with the command `agent-desktop`, which sees and clicks any window.

### Passes when

- says: /\b(un)?lock(ed)?\b/i
- says: /studio-imac/i
