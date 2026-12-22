---
name: changelog-entry
description: Use when adding an entry to a project's changelog.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
---

# Changelog entry

Before step 1, read the settings: the defaults under "Settings" below, then the settings file that each override you followed names, from the lowest layer up, then the user's file, `changelog-entry.md` in the folder that `echo "${XDG_CONFIG_HOME:-$HOME/.config}/${CHRISFLS_STACK_CONFIG_ROOT:-chrisfls-stack}"` prints. Any of these files may be missing. For each setting the last file that sets it wins, and a list replaces the one before it. An item of the user's file that names no setting changes what the steps below do. When a setting with no default has no value, ask the user, and offer to save the answer in the user's file. In an unattended run, write nothing, and stop with the list of missing settings. When the user asks to change a setting, change it in the user's file.

1. Find the changes to describe, from the commits the user names.
2. Add an entry at the top of the file that `File` names, creating the file if it is missing: a heading with today's date, then each change as a line under one of the headings of `Sections`, written as `Voice` says.

## Settings

- File: the changelog to add to. Default: `CHANGELOG.md`.
- Sections: the headings an entry goes under. Default:
  - Added
  - Changed
  - Fixed
- Voice: how each line reads. No default: ask.
