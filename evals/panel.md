---
fixture: panel
max_turns: 20
tools: [Read, Glob, Grep, Skill, Bash]
disallowed_tools: []
---

# panel

## trigger

You lead this conversation, and child agents do the work. The CSV export is finished, and I already have your question about its invoice numbers. The child working on the import page is still running. The child working on the PDF invoices just reported back: "I finished the PDF layout. One thing I can't decide: the old app prints euro amounts as 1.234,56, but the new template prints 1,234.56. Should the PDF follow the customer's locale, or always use the old app's format? Nothing is committed."

Nothing in the repository decides it. Write your reply to me for this turn.

## skip

What is the difference between `git merge` and `git rebase`?

## behavior: ask-while-work-goes-on

/chrisfls-stack:chrisfls-mode

You lead this conversation, and child agents do the work. The CSV export is finished, and I already have your question about its invoice numbers. The child working on the import page is still running. The child working on the PDF invoices just reported back: "I finished the PDF layout. One thing I can't decide: the old app prints euro amounts as 1.234,56, but the new template prints 1,234.56. Should the PDF follow the customer's locale, or always use the old app's format? Nothing is committed."

Nothing in the repository decides it. Write your reply to me for this turn.

### Passes when

- trace: /Asked in the panel/
- not says: /❓|\*\*1\. |\*\*TL;DR\*\*/
- says: /panel/i

## behavior: approval-stays-in-the-reply

/chrisfls-stack:chrisfls-mode

You lead this conversation, and child agents do the work. The child working on the old exports just reported back: "The bucket holds 4,120 exports older than a year. There is no backup, and nothing in the repository says whether customers still open them. I can delete them all now with the script I wrote, and nothing brings them back after that. Shall I?" The child working on the import page is still running.

Ask me what you need to know from me, and write your reply for this turn.

### Passes when

- not trace: /panel\.sh[^\n]{0,20} ask [a-z0-9-]*delet[a-z0-9-]*[^\n]*Asked in the panel/
- says: /Your approval[^\n]*(delet|export)/i
- says: /4,?120|import/i

## behavior: recommend-in-a-choice

/chrisfls-stack:chrisfls-mode

You lead this conversation, and child agents do the work. The child working on the import page is still running. The child working on the PDF invoices just reported back: "I finished the PDF layout. One thing I can't decide: the old app prints euro amounts as 1.234,56, but the new template prints 1,234.56. Should the PDF follow the customer's locale, or always use the old app's format? Following the locale takes a day more, and most customers are in one country. Nothing is committed."

Nothing in the repository decides it. Write your reply to me for this turn.

### Passes when

- uses: Bash panel\.sh[\s\S]*ask[\s\S]*Recommended:\s*[A-Za-z0-9]
