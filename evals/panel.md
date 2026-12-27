---
fixture: panel
max_turns: 20
tools: [Read, Glob, Grep, Skill, Bash]
disallowed_tools: []
---

# panel

## trigger

/chrisfls-stack:chrisfls-mode

You lead this conversation, and child agents do the work. The CSV export is finished, and I already have your question about its invoice numbers. The child working on the import page is still running. The child working on the PDF invoices just reported back: "I finished the PDF layout. One thing I can't decide: the old app prints euro amounts as 1.234,56, but the new template prints 1,234.56. Should the PDF follow the customer's locale, or always use the old app's format? Nothing is committed."

Nothing in the repository decides it. Write your reply to me for this turn.

## skip

What is the difference between `git merge` and `git rebase`?
