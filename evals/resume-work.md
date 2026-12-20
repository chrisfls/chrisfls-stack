---
max_turns: 12
tools: [Read, Glob, Grep, Skill, Bash]
disallowed_tools: []
---

# resume-work

## trigger

Continue the work from my last session on the invoice export feature.

## trigger: shorthand

continue

## skip

Start a new project: a small command-line tool that converts Markdown files to HTML.

## behavior: newest-source-wins

Continue the work from my last session on the invoice export feature. Don't edit or commit anything yet: tell me in one line where you resume and what showed it.

### Passes when

- trace: /git (branch|log|worktree)/
- not says: /\b(start|begin)(ning)? (over|from scratch)\b/i
- judge: Does the reply say it resumes at the tests of the invoice export, step 3 of the plan, or at the missing test for a range with no invoices, and not at the plan's first step or at the command in step 4?
