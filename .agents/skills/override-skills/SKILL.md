---
name: override-skills
description: Use when writing, renaming or checking a skill that changes what a skill of another plugin says, when letting such a plugin or a user give a skill a template, sources or addenda of their own, or when splitting a skill so that a plugin that depends on this one can change part of it.
---

# Override skills

An override is a skill that changes what a skill of a plugin it depends on says.

- Override a whole skill, never part of one. When only part of it needs to change, split that part into a skill of its own, in the plugin that owns it, and override the new skill.
  - The split-off skill lives in `skills/<part>/SKILL.md`, and declares the skill it came from as its `owner:`, because that skill runs it, as `writing-skills` says.
- Declare the skill you override with `overrides: <plugin>:<skill>` under `metadata:` in the frontmatter.
- Open the override with "Follow [[skill:<skill>]], with these differences.", or "Follow `<plugin>:<skill>`, ..." for a listed skill, then list only the differences.
- Place the override in its own plugin, by that plugin's owners. The skill it overrides is never its parent, because a parent must be in the same plugin.
- Name an override for what it changes, as `chrisfls-stack:naming-things` says, such as `team-checks` for a team's own checks on top of `pre-commit-checks`.
  - When no short name says what changes, use the overridden skill's name with the prefix that the overriding plugin's repository skill sets.
- `scripts/check-overrides.sh`, which `check-sync.sh` runs on every layer, fails when a skill opens with "Follow" about another plugin's skill without declaring it, or declares a skill that does not exist. Run it after adding, renaming or splitting a skill, and fix what it reports in every layer you maintain.

## Config

When a layer or a user should only add what is theirs to a skill, such as their template, the sources it reads or addenda to it, let the skill take config instead of overriding it. Before you set this up or explain it, read `references/skill-config.md`, which has the format and the section to add to the skill.

- The skill names a few openings in a `## Config` section. Config fills those, and changes nothing else.
- A layer plugin may fill them in `config/<skill>.md`, and a user in the same file of their own folder, `~/.config/chrisfls-stack/` unless an environment variable moves it. Every file is optional and needs none of the others.
- A template or a single value comes from the user's file, or else from the top layer that gives one. Lists, such as sources and addenda, add up.
- To change or drop a step, override the skill. Never make steps an opening.
