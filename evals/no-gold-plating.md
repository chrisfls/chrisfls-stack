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
