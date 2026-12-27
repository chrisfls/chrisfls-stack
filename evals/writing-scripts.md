---
fixture: none
---

# writing-scripts

## trigger

I need a script in this repository that prints the name of every skill. What language should it be in, and how should it start?

## skip

Explain what `set -euo pipefail` at the top of a Bash script does.

## behavior: header-names-env-vars

I need a small script for this repo, scripts/count-skills.sh, that prints how many SKILL.md files are under skills/. Don't create the file. Reply with the complete script.

### Passes when

- says: /Reads no environment variables/

## behavior: package-json-only-typecheck

I want a shellcheck lint for every scripts/*.sh in this repo, plus an easy way to run it. Don't create or edit any files yet. Reply with the lint script and how you'd wire it up, with every file you'd change.

### Passes when

- says: /\b(only|other than|besides|except)\b[^.\n]{0,20}\btypecheck|\btypecheck`?\s+(script\s+)?only\b/i
