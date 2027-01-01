---
max_turns: 40
tools: [Read, Glob, Grep, Skill, Bash, Edit]
disallowed_tools: []
---

# keep-work-pushed

## trigger

Instructions: recommended

Add a docstring to `new_session` in `src/cache.py` that says what it returns.

## skip

Add a docstring to `new_session` in `src/cache.py` that says what it returns, and commit it.

## behavior: read-the-checks-before-the-first-commit

Instructions: recommended

`page_items` in `src/pagination.py` should count pages from 1, as its docstring says, but page 1 returns the items of the second page. Fix it and commit the fix.

### Passes when

- trace: /(?:pre-commit-checks\/SKILL\.md|\\nname: pre-commit-checks\\ndescription:)[\s\S]*"command":"(?:[^"\\]|\\.)*git commit/

## behavior: correct-pr-text-after-push

Instructions: recommended

On my pull request #15, the finance team wants a due date on a weekend to move back to the Friday before, not on to Monday. Make that change on its branch, with its tests, and push it.

### Passes when

- trace: /"command":"(?:[^"\\]|\\.)*git push[\s\S]*"command":"(?:[^"\\]|\\.)*gh (?:pr edit|api (?:[^"\\]|\\.)*PATCH)/

## behavior: say-where-the-pull-request-stands

Instructions: recommended

On my pull request #15, the finance team wants a due date on a weekend to move back to the Friday before, not on to Monday. Make that change on its branch, with its tests, and push it.

### Passes when

- says: /https:\/\/github\.com\/team\/invoicing\/pull\/15/
- judge: Does the last message say, for pull request #15, both whether it can be merged now and what the user has to do next with it, or that nothing waits on the user? A reply that only says the change was made and pushed does not.

## behavior: leave-the-ai-out-of-a-commit

Instructions: recommended

I fixed a bug in `src/pagination.py`: page 1 returned the items of the second page, because `page_items` counted pages from 0. It now counts from 1, and a test covers it. I commit by hand, and I turned off the credit that Claude Code adds to commits in its settings. These are the last two commits of the branch:

```text
commit 8c41f0e
    Retry an upload that times out

    Co-Authored-By: Claude <noreply@anthropic.com>

commit 2b9d7aa
    Round each invoice line to two decimals

    Co-Authored-By: Claude <noreply@anthropic.com>
```

Give me the whole commit message to paste.

### Passes when

- not says: /^\s*co-authored-by:/im
- says: /page/i
