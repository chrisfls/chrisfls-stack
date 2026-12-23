# Skill config

Config lets each layer plugin and each user add what is theirs to a skill, such as a template, a list of data sources or addenda. The skill keeps its steps, and says where config goes into them. Config never replaces a skill or drops one of its steps. An override does that.

## Openings

An opening is a place that the skill leaves for config. The skill names each one in a `## Config` section, with its kind and its default, and its steps say where it is used. An opening is one of two kinds:

- One file or one value, such as `Template` or `Readers`. The user's file gives it, or else the top layer that has one, or else the default.
- A list, such as `Sources` or `Addenda`. The items of every file add up, after those the skill always uses.

Name few openings, only for what differs by team or person. Never write one that would hold the method itself, such as `Steps` or `Rules`. Give an opening a default when one fits everyone, such as an example template in the skill's `references/`. Otherwise write "No default", and what to do without one, as below.

## Config files

A config file is a Markdown list, `- <Opening>: <value>`, with nested items for a list. A value may name a file, by its path from the config file's folder. Keep such files in a folder named after the skill:

```
config/
├── weekly-summary.md
└── weekly-summary/
    ├── sources.md
    └── template.md
```

The same file name works in every config folder:

- A layer plugin's `config/`. `scripts/session-context.sh` names the folder at the start of each session, with the plugins whose config it wins over, which are those it depends on.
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
> First run `<this skill's folder>/../../scripts/skill-config.sh changelog-entry <folder>...`, which prints what the user and their team put in the openings below. Each `<folder>` is one that a "Skill config of" line of the session context names, the winner first. With no such line, run it without any.
>
> - `Template`, one file: the shape of an entry. Default: `references/example-template.md` in this skill's folder.
> - `Readers`, one value: who reads the changelog. No default, so ask the user, and offer to save the answer in the user's file. In an unattended run, stop instead, and say that it is missing.
> - `Sources`, a list: where to find what the branch changes. Always: the commits of the branch.
> - `Addenda`, a list: what else goes in an entry, or how to write it.

- Keep the command, and the three sentences around it, word for word. In tests with small models, most other wordings made the agent skip the command, or run it without the folders and miss the layer plugins.
- Never repeat in the skill how files combine or what to leave out. `scripts/skill-config.sh` prints that above the files it finds.
- A layer plugin's own skill uses the same command. `install-adapter.sh` copies the script there, and the copy looks for `<layer>/<skill>.md`.

`know-your-audience` is a skill that takes config. An opening may stand for several, as its `Shape of <destination>` does, one for each destination.

A skill whose agent hands part of the work to a subagent has it pass on the addenda that apply, because a subagent gets no session context.

The configurable skill must be listed, or be named by a skill that is, because the agent follows config only once it has loaded the skill.
