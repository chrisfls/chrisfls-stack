---
max_turns: 20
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
