---
name: changelog-entry
description: Use when adding an entry to a project's changelog.
user-invocable: false
disable-slash-command: true
---

# Changelog entry

## Config

First run `<this skill's folder>/../../scripts/skill-config.sh changelog-entry <folder>...`, which prints what the user and their team put in the openings below. Each `<folder>` is one that a "Skill config of" line of the session context names, the winner first. With no such line, run it without any.

- `Template`, one file: the shape of an entry. Default: `references/example-template.md` in this skill's folder.
- `Readers`, one value: who reads the changelog. No default, so ask the user, and offer to save the answer in the user's file. In an unattended run, stop instead, and say that it is missing.
- `Sources`, a list: where to find what the branch changes. Always: the commits of the branch.
- `Addenda`, a list: what else goes in an entry, or how to write it.

## Steps

1. Collect what the branch changes from each of `Sources`.
2. Add an entry at the top of `CHANGELOG.md`, creating the file if it is missing, in the shape of `Template` and worded for `Readers`. Leave out a heading with no change under it. Follow each of `Addenda`.
