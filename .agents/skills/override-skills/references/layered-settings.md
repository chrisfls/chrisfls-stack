# Layered settings

Every settings file is a Markdown list, `- <Setting>: <value>`, with nested items for a list. A setting that a file leaves out keeps the value from below it.

## The Settings section

A `## Settings` section at the end of the skill's body, with one item per setting: its name, what it does, and its default, or "No default: ask." It sits in the body, not in a reference file, because an agent that reaches the skill through an override tends to skip a separate file of defaults.

## The reading lines

Copy these into the configurable skill, before its first step, with its plugin and name:

> Before step 1, read the settings: the defaults under "Settings" below, then the settings file that each override you followed names, from the lowest layer up, then `${XDG_CONFIG_HOME:-~/.config}/<plugin>/<skill>.md`. For each setting the last file that sets it wins, and a list replaces the one before it. When a setting with no default has no value, ask the user, and offer to save the answer in that last file. In an unattended run, write nothing, and stop with the list of missing settings. When the user asks to change a setting, change it in that last file.

## The user's file

It holds only what the user chose. Never copy a default or a layer's value into it, because the user's file wins over every layer, and a copy hides the layer's later changes.
