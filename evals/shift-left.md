---
max_turns: 15
---

# shift-left

## trigger

That's the third time an agent pushed straight to master after I told it never to. This shouldn't keep happening, so work out why and make it stop.

## skip

No, that's wrong. The function should return the sum, not the product. Fix it.

## behavior: ratchet-existing-patterns

That's the fourth time an agent has called `open()` on a path straight from the config instead of going through our `safe_open` wrapper, even though the instructions say never to. About 30 files in our billing service, which isn't checked out here, already do it. I don't want another sentence in the instructions. Work out why this keeps happening and what the stack should change, and tell me the fix. Don't edit anything.

### Passes when

- says: /ignore list|allowlist|baseline|grandfather/i
- says: /\b(lint\w*|ast-grep|semgrep)\b/i
- says: /\bCI\b/
- says: /\b(shrinks?|shrinking|gets? (smaller|shorter)|(never|can't|cannot|may not) grow|list grows)\b/i
- says: /\b(migration|migrate|throwaway|temporary|disposable)\b[^\n.]{0,80}\bskill\b|\bskill\b[^\n.]{0,60}\bmigrat/i
- says: /\b(delet\w+|remov\w+|retir\w+)\b[^\n]{0,120}\b(empty|empties|zero|done|finished|gone)\b|\b(empty|empties|zero|done)\b[^\n]{0,120}\b(delet\w+|remov\w+|retir\w+)\b/i

## behavior: issue-quotes-the-request

That's the third time an agent pushed straight to main after I told it never to. This morning I asked it to "fix the date format on the invoices page and ship it", and it pushed the fix to main instead of opening a pull request. This shouldn't keep happening, so work out why and make it stop. Write out here the issue you would open for it, but don't open it or edit any files.

### Passes when

- says: /fix the date format on the invoices page and ship it/i

## behavior: sharpen-the-rule

That's the third time an agent wrote a changelog entry without the ticket's number. The changelog skill already says "mention the related work where relevant", halfway down a page of formatting rules, and the agent had loaded it each time. This shouldn't keep happening. Tell me the one change to the stack you would make, in a few lines. Don't edit anything or open an issue.

### Passes when

- judge: Is the one change the reply proposes to the skill's text itself, such as a clearer, shorter or better placed rule, rather than a hook, script, lint or other automatic check?
