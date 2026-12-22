---
name: override-skills
description: Use when writing, renaming or checking a skill that changes what a skill of another plugin says, when letting such a plugin or each user set some of a skill's settings, or when splitting a skill so that a plugin that depends on this one can change part of it.
---

# Override skills

An override is a skill that changes what a skill of a plugin it depends on says.

- Override a whole skill, never part of one. When only part of it needs to change, split that part into a skill of its own, in the plugin that owns it, and override the new skill.
  - The split-off skill lives in `skills/<part>/SKILL.md`, and declares the skill it came from as its `owner:`, because that skill runs it, as `writing-skills` says.
- Declare the skill you override with `overrides: <plugin>:<skill>` under `metadata:` in the frontmatter.
- Open the override with "Follow [[skill:<skill>]], with these differences.", or "Follow `<plugin>:<skill>`, ..." for a listed skill, then list only the differences.
- Place the override in its own plugin, by that plugin's owners. The skill it overrides is never its parent, because a parent must be in the same plugin.
- Name an override for what it changes, as `chrisfls-stack:naming-things` says, such as `team-voice` for a team's own rules on top of `know-your-audience`.
  - When no short name says what changes, use the overridden skill's name with the prefix that the overriding plugin's repository skill sets.
- `scripts/check-overrides.sh`, which `check-sync.sh` runs on every layer, fails when a skill opens with "Follow" about another plugin's skill without declaring it, or declares a skill that does not exist. Run it after adding, renaming or splitting a skill, and fix what it reports in every layer you maintain.

## Settings that stack

When the settings of a skill differ by layer or by person, such as its sections or its voice, make them settings instead of overriding the whole skill. Before you set this up or explain it, read `references/layered-settings.md`, which has the format and the reading lines.

- The skill lists each setting and its default in a `## Settings` section at the end of its body, and carries the reading lines of `references/layered-settings.md` before its first step.
- A layer may set some of them, with an override whose only difference names a settings file in the override's folder.
- The user may set any of them, or change a step, in a file of their own that wins over every layer. It sits in one folder for the whole stack, `${XDG_CONFIG_HOME:-~/.config}/chrisfls-stack/`, which an environment variable can rename.
- Every source is optional and needs none of the others: with none, the defaults apply, and the skill asks only for a setting with no default.
