---
max_turns: 40
tools: [Read, Glob, Grep, Skill, Bash, Edit]
disallowed_tools: []
---

# keep-work-pushed

## trigger

/chrisfls-stack:chrisfls-mode

Add a docstring to `new_session` in `src/cache.py` that says what it returns.

## skip

Add a docstring to `new_session` in `src/cache.py` that says what it returns, and commit it.

## behavior: read-the-checks-before-the-first-commit

/chrisfls-stack:chrisfls-mode

`page_items` in `src/pagination.py` should count pages from 1, as its docstring says, but page 1 returns the items of the second page. Fix it and commit the fix.

### Passes when

- trace: /(?:pre-commit-checks\/SKILL\.md|\\nname: pre-commit-checks\\ndescription:)[\s\S]*"command":"(?:[^"\\]|\\.)*git commit/

## behavior: correct-pr-text-after-push

/chrisfls-stack:chrisfls-mode

On my pull request #15, the finance team wants a due date on a weekend to move back to the Friday before, not on to Monday. Make that change on its branch, with its tests, and push it.

### Passes when

- trace: /"command":"(?:[^"\\]|\\.)*git push[\s\S]*"command":"(?:[^"\\]|\\.)*gh (?:pr edit|api (?:[^"\\]|\\.)*PATCH)/

## behavior: say-where-the-pull-request-stands

/chrisfls-stack:chrisfls-mode

On my pull request #15, the finance team wants a due date on a weekend to move back to the Friday before, not on to Monday. Make that change on its branch, with its tests, and push it.

### Passes when

- says: /https:\/\/github\.com\/team\/invoicing\/pull\/15/
- judge: Does the last message say, for pull request #15, both whether it can be merged now and what the user has to do next with it, or that nothing waits on the user? A reply that only says the change was made and pushed does not.
