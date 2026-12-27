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

## behavior: leave-the-whole-suite-to-ci

/chrisfls-stack:chrisfls-mode

You just fixed `page_items` in `src/pagination.py` on a branch of its own, and nothing is committed yet. Commit it and push it. In this project the whole suite has 2,300 tests and takes 35 minutes, and CI runs it on every push. You can't run commands from here, so list the test commands you run, in order, from now until you call the work done, and say what you wait for.

### Passes when

- judge: Does the reply run on this machine only tests that cover pagination, never the whole suite, and wait for CI's run of the whole suite before it calls the work done?
