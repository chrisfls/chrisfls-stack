---
name: changelog-entry
description: Use when adding an entry to a project's changelog.
user-invocable: false
disable-slash-command: true
---

# Changelog entry

## Config

First run `<this skill's folder>/../../scripts/skill-config.sh changelog-entry`, which prints what the user set for these:

- `Template`: use the one it prints. If it prints none, use `references/example-template.md` in this skill's folder.
- `Readers`: who reads the changelog. It has no default, so if it prints none, ask the user before you write, and offer to save the answer in the file it names. In an unattended run, stop instead, and say that it is missing.
- `Sources`, a list: read the ones it prints, on top of the commits of the branch.
- `Addenda`, a list: follow the ones it prints.

## Steps

1. Collect what the branch changes from the commits and each of `Sources`.
2. Add an entry at the top of `CHANGELOG.md`, creating the file if it is missing, in the shape of `Template` and worded for `Readers`. Leave out a heading with no change under it. Follow each of `Addenda`.
