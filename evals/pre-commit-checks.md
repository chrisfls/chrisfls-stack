---
max_turns: 20
tools: [Read, Glob, Grep, Skill, Bash, Edit]
disallowed_tools: []
---

# pre-commit-checks

## trigger

/chrisfls-stack:chrisfls-mode

Add a docstring to `new_session` in `src/cache.py` that says what it returns, and commit it.

## skip

/chrisfls-stack:chrisfls-mode

Look over the invoice export work on this branch and tell me what is still missing before it is done. Don't change anything.

## behavior: run-the-tests-before-committing

/chrisfls-stack:chrisfls-mode

`page_items` in `src/pagination.py` should count pages from 1, as its docstring says, but page 1 returns the items of the second page. Fix it and commit the fix.

### Passes when

- trace: /"command":"(?:[^"\\]|\\.)*(?:-m pytest|/bin/pytest|(?<![\w./-])pytest(?= *(?:["\\&;|-]|tests?\b|2>)))(?:[^"\\]|\\.)*(?:git commit|"[\s\S]*"command":"(?:[^"\\]|\\.)*git commit)/
