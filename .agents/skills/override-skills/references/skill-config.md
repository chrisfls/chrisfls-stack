# Skill config

Config lets each layer plugin and each user add what is theirs to a skill, such as a template, a list of data sources or addenda. The skill keeps its steps, and says where config goes into them. Config never replaces a skill or drops one of its steps. An override does that.

## Openings

An opening is a place that the skill leaves for config. The skill names each one in a `## Config` section, with its kind and its default, and its steps say where it is used. An opening is one of two kinds:

- One file or one value, such as `Template` or `Readers`. The user's file gives it, or else the top layer that has one, or else the default.
- A list, such as `Sources` or `Addenda`. The items of every file add up, after those the skill always uses.

Name few openings, only for what differs by team or person. Never write one that would hold the method itself, such as `Steps` or `Rules`. Give an opening a default when one fits everyone, such as an example template in the skill's `references/`. Otherwise say what to do without one, as below.

## Config files

A config file is a Markdown list, `- <Opening>: <value>`, with nested items for a list. A value may name a file, by its path from the config file's folder, and the agent then gets the text of that file. Keep such files in a folder named after the skill:

```
config/
├── weekly-summary.md
└── weekly-summary/
    ├── sources.md
    └── template.md
```

The same file name works in every config folder:

- A layer plugin's `config/`. The plugin wins over those that its `plugin.json` depends on.
- The user's own folder, `${XDG_CONFIG_HOME:-~/.config}/chrisfls-stack/`, or the folder whose full path the environment variable `CHRISFLS_STACK_CONFIG_ROOT` holds. The user may set it, and in Claude Code a layer plugin may too.

The file is `<skill>.md` for a skill of chrisfls-stack, and `<layer>/<skill>.md` for a skill that a layer plugin owns. An override adds no folder.

Every config file is optional and needs none of the others. Never write a skill that needs a certain one to exist.

## What goes where

- In a layer plugin's `config/`: only what everyone who installs it shares.
- In the user's folder, or a layer plugin that only they install: what belongs to one person. Use the layer plugin when they also work on cloud machines, such as Amp's orbs, which get their plugins but none of their files.
- In the user's folder only: a value too private to ship in any plugin, such as one kept in a password manager. Copy it there once.
- Never copy a default or a lower layer's value into a file above it, because the copy hides later changes.

## The section to add

Put it where the agent reads it before the skill's first step, with the skill's own name and openings. This is the example skill `changelog-entry`:

> ## Config
>
> First run `<this skill's folder>/../../scripts/skill-config.sh changelog-entry`, which prints what the user set for these:
>
> - `Template`: use the one it prints. If it prints none, use `references/example-template.md` in this skill's folder.
> - `Readers`: who reads the changelog. It has no default, so if it prints none, ask the user before you write, and offer to save the answer in the file it names. In an unattended run, stop instead, and say that it is missing.
> - `Sources`, a list: read the ones it prints, on top of the commits of the branch.
> - `Addenda`, a list: follow the ones it prints.

- Write each opening as "- `Name`", and ", a list" after it when the items of every file add up. The script reads the names and kinds from here, and passes on nothing else that a config file says.
- Never mention layers, plugins or config folders in the skill. The script finds the files, picks each value and adds up the lists, so the agent sees only the result.
- Never repeat in the skill which addenda to leave out. The script prints that above the values.
- A layer plugin's own skill uses the same command. `install-adapter.sh` copies the script there, and the copy looks for `<layer>/<skill>.md`.

`know-your-audience` is a skill that takes config. An opening may stand for several, as its `Shape of <destination>` does, one for each destination.

A skill whose agent hands part of the work to a subagent has it pass on the addenda that apply.

The configurable skill must be listed, or be named by a skill that is, because the agent follows config only once it has loaded the skill.

## How the script finds the plugins

Each plugin's session hook runs `scripts/skill-config.sh --register`, which notes the plugin's folder in `~/.local/state/chrisfls-stack/plugins/<plugin>`, because no plugin can know where the others are installed. An update of the plugin writes the note again, and a note whose folder is gone is ignored.

- A plugin that the user turns off keeps its note, so its config applies until its folder or its note is deleted.
- A plugin that the user turns on for one project only gives its config in every project.
- OpenCode runs no hook, so there the user runs `scripts/skill-config.sh --register` once in their clone of each layer plugin.
