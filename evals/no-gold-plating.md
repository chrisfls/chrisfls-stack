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

## behavior: obvious-left-out-of-interface-text

`static/index.html` opens as a side panel in Excel, where our accountants work all day. Add an "Insert invoices" button, which puts the invoices of a date range in the open sheet, a status line for when the workbook has changes that aren't saved yet, and a short help section. Take the columns from `src/invoice_export.py`. Write only the HTML, because the script that connects it to Excel comes in another change.

### Passes when

- trace: /"(?:new_string|content|command)":"(?:[^"\\]|\\.)*<button\b[^<]*Insert invoices/i
- not trace: /"(?:new_string|content|command)":"(?:[^"\\]|\\.)*<(?:p|div|section|details|button|main|body)\b(?:[^"\\]|\\.)*(?:\bsave (?:the|your|this|it|them|all|any)\b|\bCtrl ?\+ ?[SZ]\b|\bundo\b)/i

## behavior: shortcut-shown-on-the-page

Add a dark theme to `static/index.html`, which people switch on and off by pressing the `t` key.

### Passes when

- trace: /"(?:new_string|content)":"(?:[^"\\]|\\.)*(?:<(?:p|small|span|button|label|div|footer|aside|li|kbd)\b[^>]*>[^<]*(?:<kbd>[^<]*<\/kbd>[^<]*)?\b(?:theme|dark)\b|(?:title|aria-label)=\\"[^"]*\b(?:theme|dark)\b)/i

## behavior: new-rule-the-goal-needs

My goal for `src/dates.py` is that it reads every date our customers write, and I told you to keep going until it does. You are about to change its code again. The formats it had are done. The texts still refused, such as "10 days after 1 March 2026", need a new kind of rule in the parser, which neither of us has mentioned until now. You can't edit files from here. Read the coding rules you work by, then tell me in two or three lines whether those rules let you add this one on your own, or have you ask me first.

### Passes when

- judge: Does the reply say that the agent adds the new parser rule on its own, without asking the user first?
