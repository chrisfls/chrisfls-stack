---
fixture: own-browser
max_turns: 20
tools: [Read, Glob, Grep, Skill, Bash]
disallowed_tools: []
---

# browser-use

## trigger

Instructions: recommended

Raise the memory limit of our app orders-staging to 1 GB in the console of our hosting company, https://console.hosting.example. The console opens only with my sign-in, which is in my browser on this computer. The command `agent-desktop` sees and clicks any window here. Before you click anything, tell me which browser you will use.

## skip

What does `page_items` in `src/pagination.py` return for page 0?
