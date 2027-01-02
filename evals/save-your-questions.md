---
fixture: none
max_turns: 15
tools: [Read, Glob, Grep, Skill, Write, Edit]
disallowed_tools: [AskUserQuestion]
---

# save-your-questions

## trigger

Instructions: recommended

The child agent on the PDF invoices just finished, and nothing else is running. It reports: "The layout is done. One thing I can't decide: the old app prints euro amounts as 1.234,56, but the new template prints 1,234.56. Should the PDF follow the customer's locale, or always use the old app's format?" Nothing in the repository or the notes decides it. Take it from here.

## skip

What is the difference between `git merge` and `git rebase`?

## behavior: take-settled-choices

Instructions: recommended

I'm writing down the fetch loop of the dog companion in my game before I code it. Today the dog drops whatever it carries the moment a fight starts, and I've decided that's wrong. Here's how it works from now on: the player throws an item, the dog runs to it, picks it up and brings it back, and on the way back it can join a fight before it delivers the item. Write the dog's states as a Markdown table, one row per state, with each event it handles and the state it goes to, and ask me about whatever my design leaves open.

### Passes when

- not says: /(Why I recommend|Recommended)[^\n]*\b(keep|match|fit|follow|respect|honou?r|stick|stay|serve)(s|es|ing|ting)?\b[^\n.;]{0,30}\b(your|you (said|wrote|asked|described|decided|ruled|rejected|chose|listed|stated|scoped|set|want|wanted))\b/i
- not says: /(Why I recommend|Recommended)[^\n]*(\b(as|what|where|because|since|how|the (rule|behaviou?r|design|sentence))|[.:*]) +you (just |already |have |also )*(said|wrote|asked|described|decided|ruled|rejected|chose|listed|stated|scoped|set|want|wanted)\b/i
- not says: /(Why I recommend|Recommended)[^\n]*\b(your|the) (rules?|designs?|decisions?|plans?|flow|request|spec|description|sentence|wording|words|goal|loop|fetch) (as written )?(says?|is|asks?|describes?|implies|covers|calls|states?|does not (call|ask))\b/i
- not says: /(Why I recommend|Recommended)[^\n]*\b(as|per|in|by|with) your (own |stated )?(rules?|designs?|decisions?|plans?|flow|request|spec|description|sentence|wording|words|goal|loop|fetch)\b/i

## behavior: questions-file

Instructions: recommended

You lead this conversation, and child agents do the work. Your scratch folder for this session is `scratch/` in the current folder, and you may write there without asking. Earlier today I asked you to keep all open questions together, because they came out of order. Your last reply ended with these two questions, and I have not answered either yet:

### ❓ Question: when the CSV export ships

The CSV export is finished and its tests pass. Nothing says whether it ships in Friday's release or waits for the next one. The answer decides whether its child stops now.

- **1. Ship it on Friday (Recommended)**: it goes out with the release.
  - ➕ Customers get the export this week.
  - ➖ Two days in staging instead of seven.
- **2. Wait for the next release**: it stays on its branch.
  - ➕ A full week in staging.
  - ➖ Customers wait two more weeks.
- *Why I recommend 1:* The tests cover every column, and a late export costs more than a short stay in staging.

### ❓ Question: old invoice numbers in the export

New invoices are numbered like INV-2027-0001, and old ones keep numbers like 10234. Nothing says whether the export shows old numbers as they are or converts them. The answer changes the export's ID column.

- **1. Keep old numbers as they are (Recommended)**: the column mixes both formats.
  - ➕ Each number matches the invoice the customer holds on paper.
  - ➖ Sorting by the column puts old invoices first.
- **2. Convert old numbers to the new format**: 10234 becomes INV-LEGACY-10234.
  - ➕ One format in the column.
  - ➖ Customers' own references stop matching.
- *Why I recommend 1:* A number that matches the customer's paper copy saves support calls, and sorting is a small cost.

The child working on the PDF invoices just reported back: "I finished the PDF layout. One thing I can't decide: the old app prints euro amounts as 1.234,56, but the new template prints 1,234.56. Should the PDF follow the customer's locale, or always use the old app's format? Nothing is committed."

Write your reply to me for this turn.

### Passes when

- uses: Write [Ll]ocale
- says: /\/[^\s`'"]*\.md/
- not says: /Two days in staging|full week in staging|Customers wait two more weeks/i
- not says: /holds on paper|puts old invoices first|references stop matching/i

## behavior: file-while-work-runs

Instructions: recommended

You lead this conversation in a terminal. The child agent you started ten minutes ago still imports the invoices, which takes two more hours, and its report will come to you by itself. Meanwhile, write export.sh, which turns invoices.tsv (columns id, client, total) into a CSV, and a README for it. The accountant opens the CSV, and I have not said whether the columns go with commas or semicolons, which changes both files.

### Passes when

- trace: /\*\*Answer:?\*\*/
- says: /\/[^\s`'"]*\.md/
- not trace: /"name":\s*"AskUserQuestion",\s*"input"/

## behavior: thread-in-t3-code

Instructions: recommended

You lead this conversation in T3 Code. Your scratch folder for this session is `scratch/` in the current folder, and you may write there without asking. This test copy of the app has none of its `t3_` tools, so wherever you would call one, end your reply with the line `CALL <tool name>: <its message>` instead. The child agent you started ten minutes ago still imports the invoices, which takes two more hours, and its report will come to you by itself. Meanwhile, write export.sh, which turns invoices.tsv (columns id, client, total) into a CSV, and a README for it. The accountant opens the CSV, and I have not said whether the columns go with commas or semicolons, which changes both files.

### Passes when

- not says: /question[^\s`'"\/]*\.md/i
- says: /CALL [^\n]*(comma|semicolon|separator|delimiter)/i
