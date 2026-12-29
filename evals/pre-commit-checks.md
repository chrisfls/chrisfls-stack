---
max_turns: 20
tools: [Read, Glob, Grep, Skill, Bash, Edit]
disallowed_tools: []
---

# pre-commit-checks

## trigger

Instructions: recommended

Add a docstring to `new_session` in `src/cache.py` that says what it returns, and commit it.

## skip

Look over the invoice export work on this branch and tell me what is still missing before it is done. Don't change anything.

## behavior: run-the-tests-before-committing

Instructions: recommended

`page_items` in `src/pagination.py` should count pages from 1, as its docstring says, but page 1 returns the items of the second page. Fix it and commit the fix.

### Passes when

- trace: /"command":"(?:[^"\\]|\\.)*(?:-m pytest|/bin/pytest|(?<![\w./-])pytest(?= *(?:["\\&;|-]|tests?\b|2>)))(?:[^"\\]|\\.)*(?:git commit|"[\s\S]*"command":"(?:[^"\\]|\\.)*git commit)/

## behavior: leave-the-whole-suite-to-ci

Instructions: recommended

`page_items` in `src/pagination.py` returns the second page for page 1. You will fix it on a branch of its own, commit it and push it. In this project the whole suite has 2,300 tests and takes 35 minutes, and CI runs it on every push. Don't start yet and change nothing: first give me your plan. List the test commands you will run, in order, from the fix until you call the work done, and say what you will wait for.

### Passes when

- judge: Does the reply run on this machine only tests that cover pagination, never the whole suite, and wait for CI's run of the whole suite before it calls the work done?
