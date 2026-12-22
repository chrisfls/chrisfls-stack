# Layered settings

Three kinds of source can change or configure a skill, on top of its defaults:

1. A public layer plugin, with an override.
2. A private layer plugin, with an override.
3. The user's own file, which they may keep public or private.

Each one is optional, needs none of the others, and may change what the skill does, set some of its settings, or both. With none, the skill's defaults apply. Never write a skill that needs a certain source to exist.

Every settings file is a Markdown list, `- <Setting>: <value>`, with nested items for a list. A setting that a file leaves out keeps the value from below it.

## The Settings section

A `## Settings` section at the end of the skill's body, with one item per setting: its name, what it does, and its default, or "No default: ask." It sits in the body, not in a reference file, because an agent that reaches the skill through an override tends to skip a separate file of defaults.

## Where the user's file is

`${XDG_CONFIG_HOME:-~/.config}/<root>/<layer>/<skill>.md`

- `<root>`: one folder for the whole stack, `chrisfls-stack`, or the folder that the environment variable `CHRISFLS_STACK_CONFIG_ROOT` names, so that a layer plugin can give the stack a folder of its own.
- `<layer>`: only for a skill that a layer plugin owns, that plugin's name. A skill of chrisfls-stack has no such folder, even when a layer overrides it.
- `<skill>`: the name of the skill that has the Settings section, not of an override.

## The reading lines

Copy these into the configurable skill, before its first step, with its own name. For a skill of a layer plugin, write `<layer>/<skill>.md` in place of `<skill>.md`:

> Before step 1, read the settings: the defaults under "Settings" below, then the settings file that each override you followed names, from the lowest layer up, then the user's file, `<skill>.md` in the folder that `echo "${XDG_CONFIG_HOME:-$HOME/.config}/${CHRISFLS_STACK_CONFIG_ROOT:-chrisfls-stack}"` prints. Any of these files may be missing. For each setting the last file that sets it wins, and a list replaces the one before it. An item of the user's file that names no setting changes what the steps below do. When a setting with no default has no value, ask the user, and offer to save the answer in the user's file. In an unattended run, write nothing, and stop with the list of missing settings. When the user asks to change a setting, change it in the user's file.

## What the user's file holds

Only what the user chose. Never copy a default or a layer's value into it, because the user's file wins over every layer, and a copy hides the layer's later changes.

A value that belongs to one person goes in that person's own configuration: their file, or a layer plugin that only they install. Whether they share it is their choice. A layer plugin that others install ships only what all its users share.

A value too private to ship in any plugin, such as one kept in a password manager or a shared drive, is copied into the user's file once and read from there, not fetched from its source on each use. That source is no layer, so the copy hides nothing.
