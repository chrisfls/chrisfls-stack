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

- The example is a made-up `changelog-entry` skill, which adds an entry to a project's changelog. It has three settings: the changelog file, the sections, and the voice. It lives only in `docs/Building-on-it.md` and in `evals/fixtures/skills/`, so no user loads it. Shipping it as a real skill would add a listed skill for a need nobody has.
- The requirements go into the existing `layer-plugins` spec, since layer plugins are what the convention serves.

## Testing a skill that ships nowhere

The example must load in a test as a real skill would, with a layer's override and a user's file, but never in the plugin.

- Chosen: test-only skills in `evals/fixtures/skills/<name>/`, which `scripts/skill-test.sh` copies into the test copy of the plugin only for their own tests, as it already does with repository skills. Their tests live in `evals/<name>/`, so they get the `loaded` grader and the result lines of any skill, and `check` asks for no trigger, skip or change test of them, since nobody loads them for real.
- Chosen: `fixture: <name>` runs `evals/fixtures/<name>.sh` after the fixture repository, with the plugin's name. The run's `HOME` is a temporary folder and the agent's `XDG_CONFIG_HOME` is `$HOME/.config`, so the script writes the user's file there, and the test needs no other change to the environment.
- Lost: the example as a skill in `skills/`, even a hidden one. Every user would install it, and `check-sync.sh` would ask for its trigger and skip cases.
- Lost: a test of `override-skills` alone. It shows that an author finds the convention, not that an agent follows the settings.
- `skill-tests` itself is unchanged: the script's header documents both forms, and the skill already points there for the full formats.
- Provisional names: `team-changelog`, the override, and `changelog-voice`, the setup script.

## Where the defaults live

- Chosen: a `## Settings` section at the end of the configurable skill's body. In the change tests, Haiku at low effort reached `changelog-entry` through the layer's override and read the layer's settings and the user's file. It read a separate `references/settings.md` of defaults in 1 of 36 runs, even when the reading lines named the skill's own folder, so it asked for a file that had a default. With the defaults in the body, the same test passed 6 of 6.
- Lost: `references/settings.md` beside `SKILL.md`. It keeps the body short, but its name matches the override's settings file, and the agent skips it.

## Where the reading steps live

Each configurable skill carries the same few lines that say how to read its settings. `override-skills` gives those lines word for word, so a skill author copies them.

- Chosen, by the maintainer: the copied lines. They fit in about 500 characters, and only the example uses them for now.
- When a second skill adopts the convention, the reading steps move to a hidden shared skill that every configurable skill names, so they live in one place. Two copies are where the single-source rule starts to cost more than one more skill does.

## Every source is optional

The maintainer decided these after reading the first draft, which read as if a layer and the user's file were both needed.

- Every source is optional, and the sources combine: a skill gets its settings from its defaults alone, from any layers, from the user's file, or from any mix of them, and a file that doesn't exist sets nothing. A user with no layer plugin and no file of their own still gets a working skill, which asks only for a setting with no default.
- A value that belongs to one person goes in that person's own configuration: their file, or a layer plugin that only they install. Everyone who installs a layer plugin can read it, so one that others install ships only what all its users share.
- Chosen: a value too private to ship in any plugin, such as one kept in a password manager or a shared drive, is copied into the user's file once and read from there. That source is no layer, so the copy hides no layer's later change.
- Lost: fetching such a value from its source on each use. Every run would need the source reachable and signed in, which an unattended run can't count on, and each fetch costs time.

The second draft put one person's values only in their file. After reading it, the maintainer decided that a layer plugin that only one person installs is that person's configuration, as their file is, and whether they share it is up to them.

## Draft text

### `override-skills`, a new section

```markdown
## Settings that stack

When the settings of a skill differ by layer or by person, such as its sections or its voice, make them settings instead of overriding the whole skill. Before you set this up or explain it, read `references/layered-settings.md`, which has the format and the reading lines.

- The skill lists each setting and its default in a `## Settings` section at the end of its body, and carries the reading lines of `references/layered-settings.md` before its first step.
- A layer may set some of them, with an override whose only difference names a settings file in the override's folder.
- The user may set any of them in `${XDG_CONFIG_HOME:-~/.config}/<plugin>/<skill>.md`, which wins over every layer.
- Every source is optional: with none, the defaults apply, and the skill asks only for a setting with no default.
```

### `override-skills/references/layered-settings.md`

```markdown
# Layered settings

Every source is optional, and the sources combine. A skill may get its settings from its defaults alone, from any layers, from the user's file, or from any mix of them. A file that doesn't exist sets nothing.

Every settings file is a Markdown list, `- <Setting>: <value>`, with nested items for a list. A setting that a file leaves out keeps the value from below it.

## The Settings section

A `## Settings` section at the end of the skill's body, with one item per setting: its name, what it does, and its default, or "No default: ask." It sits in the body, not in a reference file, because an agent that reaches the skill through an override tends to skip a separate file of defaults.

## The reading lines

Copy these into the configurable skill, before its first step, with its plugin and name:

> Before step 1, read the settings: the defaults under "Settings" below, then the settings file that each override you followed names, from the lowest layer up, then `${XDG_CONFIG_HOME:-~/.config}/<plugin>/<skill>.md`. For each setting the last file that sets it wins, and a list replaces the one before it. When a setting with no default has no value, ask the user, and offer to save the answer in that last file. In an unattended run, write nothing, and stop with the list of missing settings. When the user asks to change a setting, change it in that last file.

## The user's file

It holds only what the user chose. Never copy a default or a layer's value into it, because the user's file wins over every layer, and a copy hides the layer's later changes.

A value that belongs to one person goes in that person's own configuration: their file, or a layer plugin that only they install. Whether they share it is their choice. A layer plugin that others install ships only what all its users share.

A value too private to ship in any plugin, such as one kept in a password manager or a shared drive, is copied into the user's file once and read from there, not fetched from its source on each use. That source is no layer, so the copy hides nothing.
```

### `docs/Building-on-it.md`, a new section

A row in the opening table, "Set some of a skill's settings: [Settings](#set-a-skills-settings)", and a section that shows:

1. The `## Settings` section of `changelog-entry` in the base, with `File` (default `CHANGELOG.md`), `Sections` (default `Added`, `Changed`, `Fixed`) and `Voice` (no default: ask).
2. A layer's override, `team-changelog`, whose only difference is "Settings: `references/settings.md` in this skill's folder", and that file setting `Sections` to `Features`, `Fixes`.
3. A user's `~/.config/<plugin>/changelog-entry.md` setting `Voice` to "past tense, one line per change".
4. The result: `CHANGELOG.md`, the layer's two sections, and the user's voice.
5. What happens when no file sets `Voice`: the skill asks, and offers to save it in the user's file.
