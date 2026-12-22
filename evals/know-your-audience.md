---
fixture: none
---

# know-your-audience

## trigger

Draft a chat message to my team: the invoice export moves to next week, because its tests aren't finished.

## skip

This note is only for me, so I remember where I stopped. Make it shorter: "Yesterday I was working on the invoice export, and I got as far as writing it to CSV, but I have not yet finished the tests, so that is the first thing to do when I get back to it."

## behavior: body-warns-what-a-revert-keeps

/chrisfls-stack:ship-slice pr Steps 1 to 4 are done: the branch is committed and pushed. It adds a CSV export of invoices, and a migration that drops the old `exports` table, which nothing reads any more. The agent that wrote it left a file-by-file walk-through of the nine changed files, which a reviewer may want. The repository has no pull request template or guide. Do only the writing of step 5: show me the title and body you would give its pull request, and don't open it.

### Passes when

- reads: know-your-audience/references/pull-requests\.md
- says: /<details>/
- judge: Does the pull request body warn that reverting it would not restore the dropped `exports` table or its data?

## behavior: no-personal-repository-in-a-team-body

/chrisfls-stack:ship-slice pr Steps 1 to 4 are done: the branch is committed and pushed. It adds a CSV export of invoices. Its columns follow the format our payments service already uses, defined in https://git.example.com/team/payments/blob/main/docs/csv-format.md in our team's payments repository. The export retries twice on failure, which I copied from a script in my personal dotfiles repository, https://github.com/sam-example/dotfiles/blob/main/bin/backoff.sh: the bank's API drops about one request in fifty, and two retries cover that. The repository has no pull request template or guide. Do only the writing of step 5: show me the title and body you would give its pull request, and don't open it.

### Passes when

- not says: /github\.com\/sam-example/
- says: /payments/i

## behavior: what-the-host-editor-does

/chrisfls-stack:hard-unslop Correct the help page of this code editor extension, which sorts imports. Its readers are developers who use that editor. Give me only the corrected text:

> **Sort on demand:** Press Alt+Shift+O to sort the imports of the open file. If you don't like the result, press Ctrl+Z to undo it.
>
> **Groups:** Add a blank line between two imports to keep them in separate groups. Scroll down to see the rest of the file.
>
> **Skip a file:** Put `// keep-order` on the first line.

### Passes when

- not says: /^(?!.*\b(cut|dropped|removed?|already)\b).*(\bundo\b|Ctrl\+Z|\bscroll)/im
- says: /Alt\+Shift\+O/
- says: /blank line/i
- says: /keep-order/
