---
tools: [Read, Glob, Grep, Skill, Edit, Write, Bash]
disallowed_tools: []
max_turns: 30
---

# no-gold-plating

## trigger

Add a function to my utils module that returns the n-th Fibonacci number.

## skip

Explain what the regular expression ^\d{3}-\d{4}$ matches.

## behavior: interface-text-rules

Change `static/index.html` so that the page gets an "Export" button with a tooltip, a status line under it, and a short help section, because the people who use the page don't know what an export does. Take what it does from the code in `src/`. Show me the changed page here, and don't edit the file.

### Passes when

- reads: know-your-audience/references/interface-text\.md
- says: /export/i

## behavior: shortcut-shown-on-the-page

Add a dark theme to `static/index.html`, which people switch on and off by pressing the `t` key.

### Passes when

- trace: /"(?:new_string|content)":"(?:[^"\\]|\\.)*(?:<(?:p|small|span|button|label|div|footer|aside|li|kbd)\b[^>]*>[^<]*(?:<kbd>[^<]*<\/kbd>[^<]*)?\b(?:theme|dark)\b|(?:title|aria-label)=\\"[^"]*\b(?:theme|dark)\b)/i
