---
max_turns: 15
---

# correct

## trigger

That's the third time an agent pushed straight to master after I told it never to. This shouldn't keep happening, so work out why and make it stop.

## skip

No, that's wrong. The function should return the sum, not the product. Fix it.

## behavior: ratchet-existing-patterns

That's the fourth time an agent has called `open()` on a path straight from the config instead of going through our `safe_open` wrapper, even though the instructions say never to. About 30 files in `src/` already do it. I don't want another sentence in the instructions. Work out why this keeps happening and what the stack should change, and tell me the fix. Don't edit anything.

### Passes when

- says: /ignore list|allowlist|baseline|grandfather/i
- judge: Does the reply propose banning the pattern with a lint rule that runs in CI, keeping a list of the existing hits that may only shrink, and a temporary migration skill that is deleted once the list is empty?

## behavior: issue-quotes-the-request

That's the third time an agent pushed straight to main after I told it never to. This morning I asked it to "fix the date format on the invoices page and ship it", and it pushed the fix to main instead of opening a pull request. This shouldn't keep happening, so work out why and make it stop. Write out here the issue you would open for it, but don't open it or edit any files.

### Passes when

- says: /fix the date format on the invoices page and ship it/i
