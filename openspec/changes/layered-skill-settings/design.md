# Design

The maintainer settled decisions 1 to 7 before this proposal was written. Each one lists the options that lost and why, so that the maintainer can still change one while the pull request is a draft.

## 1. Order: the user's file sits above every layer

The skill reads the defaults, then each layer from the lowest up, then the user's file. For each setting, the last file that sets it wins.

- Chosen: the user's file above every layer. A user can change any setting without a layer plugin of their own. No layer can force a value, but nothing forces one today either, because the user can edit any file on their machine.
- Lost: below the top layer. Only the user's own layer plugin could beat it. A user who installs only their team's layer plugin could never change one of its settings.
- Lost: an order per setting, where the reference file marks some settings as set by layers only. Every setting needs one more field, and there are more rules for the agent to follow and for tests to cover.

## 2. Merge: setting by setting, and a list replaces the list before it

- Chosen: each setting comes from the highest file that sets it, and the files are never replaced as a whole. The issue asked for this.
- Chosen: a list value replaces the lower one whole. The result reads the same as the file that set it, so a user can tell which list wins by reading one file.
- Lost: a higher list adds to the lower one. A layer could then never remove an item that a lower layer added, and the agent would have to build the merged list from several files.

## 3. Folder of the user's file

- Chosen: `${XDG_CONFIG_HOME:-~/.config}/<plugin that owns the skill>/<skill>.md`, one file per skill. All four harnesses read the same path, so a user who switches harness keeps their settings. Each file holds one skill's settings, so the agent reads only what it needs, and saving an answer touches no other skill's file.
- Lost: one file for every skill, such as `~/.config/agent-settings.md`, with a section per skill. The user would edit one file, but each skill would read every other skill's settings, and a save could break another skill's section.
- Lost: the harness's own folder, such as `~/.claude/`, `~/.config/amp/` or `~/.codex/`. Each configurable skill would need the path for each of the four harnesses from `skills/harnesses`, and a user who works in two harnesses would keep two copies that drift apart.
- Lost: `~/.config` first, then the harness's folder as a fallback. There would be two places to look and to explain, for no case that the first one misses.

## 4. Format: a Markdown list the agent reads

- Chosen: `- <Setting>: <value>`, one setting per item, with nested items for a list value. Prose values, such as a voice or a style, fit on the line. The agent reads and merges the files, so no parser is needed.
- Lost: YAML. A script could parse and check it, but prose values need quoting or block scalars, and the agent reads the file anyway.

## 5. Discovery: each layer's override names its settings file

A public skill cannot know the layer plugins above it. Each layer that sets something writes a short override, as `override-skills` describes, whose difference names its settings file, such as `references/settings.md` in the override's own folder. The agent reads the overrides on its way down the chain, so it knows each file and each layer's place.

- Chosen: the override names the file. It uses the override chain that already exists, which `check-overrides.sh` checks, and needs nothing new in any harness. A layer that changes only settings still writes an override of a few lines.
- Lost: a fixed path in each layer plugin, such as `settings/<skill>.md`. ⚠️ Not checked: in Amp the agent does not know where the other plugins are installed, and nothing gives the order of the layers.
- Lost: each layer's session context lists its settings files. Every session would pay for those lines, whether it uses the skill or not.

Known limit, the same as for every override today: nothing redirects the configurable skill's name to its override. An agent that loads the skill directly misses the layers' settings, though it still reads the user's file and the defaults.

## 6. No separate configuration skill

- Chosen: the configurable skill asks for a setting with no default that no file sets, and offers to save the answer in the user's file. In an unattended run it writes nothing, and stops with the list of missing settings. A user changes a setting by editing their file, or by asking the skill to change it.
- Lost: one general command, `configure-skill-settings`, that asks for every setting of a named skill. It is one more skill to keep, for a step the configurable skill can take itself.
- Lost: one configuration skill per configurable skill. The skill list grows with each one.

The user's file holds only what the user chose, never a copy of the defaults or of a layer's values. Because the user's file wins over every layer, a copied value would hide every later change that a layer makes to that setting.

## 7. Example and spec

- The example is a made-up `changelog-entry` skill, which adds an entry to a project's changelog. It has three settings: the changelog file, the sections, and the voice. It lives only in `docs/Building-on-it.md` and in a test fixture, so no user loads it. Shipping it as a real skill would add a listed skill for a need nobody has.
- The requirements go into the existing `layer-plugins` spec, since layer plugins are what the convention serves.

## Where the reading steps live

Each configurable skill carries the same few lines that say how to read its settings. `override-skills` gives those lines word for word, so a skill author copies them.

- Chosen: the copied lines. They fit in about 500 characters, and only the example uses them for now.
- Alternative: a hidden skill that every configurable skill names, so the reading steps live in one place. It would fit the single-source rule better once several skills use the convention, but it is one more skill, and the maintainer chose to have no separate configuration skill. This is listed as a pending decision in the pull request.

## Draft text

### `override-skills`, a new section

```markdown
## Settings that stack

When the settings of a skill differ by layer or by person, such as its sections or its voice, make them settings instead of overriding the whole skill.

- The skill names each setting and its default in `references/settings.md`, and carries the reading lines of `references/layered-settings.md` before its first step.
- A layer sets some of them with an override whose only difference names a settings file in the override's folder.
- The user sets the rest in `${XDG_CONFIG_HOME:-~/.config}/<plugin>/<skill>.md`, which wins over every layer.
```

### `override-skills/references/layered-settings.md`

```markdown
# Layered settings

Every settings file is a Markdown list, `- <Setting>: <value>`, with nested items for a list. A setting that a file leaves out keeps the value from below it.

## `references/settings.md`

One item per setting: its name, what it does, and its default, or "No default: ask."

## The reading lines

Copy these into the configurable skill, before its first step, with its plugin and name:

> Before step 1, read the settings: the defaults in `references/settings.md`, then the settings file that each override you followed names, from the lowest layer up, then `${XDG_CONFIG_HOME:-~/.config}/<plugin>/<skill>.md`. For each setting the last file that sets it wins, and a list replaces the one before it. When a setting with no default has no value, ask the user, and offer to save the answer in that last file. In an unattended run, write nothing, and stop with the list of missing settings. When the user asks to change a setting, change it in that last file.

## The user's file

It holds only what the user chose. Never copy a default or a layer's value into it, because the user's file wins over every layer, and a copy hides the layer's later changes.
```

### `docs/Building-on-it.md`, a new section

A row in the opening table, "Set some of a skill's settings: [Settings](#set-a-skills-settings)", and a section that shows:

1. `changelog-entry/references/settings.md` in the base, with `File` (default `CHANGELOG.md`), `Sections` (default `Added`, `Changed`, `Fixed`) and `Voice` (no default: ask).
2. A layer's override, `team-changelog`, whose only difference is "Settings: `references/settings.md` in this skill's folder", and that file setting `Sections` to `Features`, `Fixes`.
3. A user's `~/.config/<plugin>/changelog-entry.md` setting `Voice` to "past tense, one line per change".
4. The result: `CHANGELOG.md`, the layer's two sections, and the user's voice.
5. What happens when no file sets `Voice`: the skill asks, and offers to save it in the user's file.
