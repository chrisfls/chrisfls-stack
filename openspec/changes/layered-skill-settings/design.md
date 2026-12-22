# Design

The maintainer settled decisions 1 to 7 before this proposal was written. Each one lists the options that lost and why, so that the maintainer can still change one. Reviewing the pull request, the maintainer changed decision 3 and widened what the user's file can do.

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

The maintainer set this shape in review: `${XDG_CONFIG_HOME:-~/.config}/<root>/<layer>/<skill>.md`.

- Chosen: one folder for the whole stack, named after its root plugin, `chrisfls-stack`. The user finds, backs up or shares every file from one place, whichever plugins they install.
- Chosen: `CHRISFLS_STACK_CONFIG_ROOT` names another folder, for a layer plugin that gives the stack its own. It holds a folder name under `${XDG_CONFIG_HOME:-~/.config}`, not a full path, because `XDG_CONFIG_HOME` already moves the parent.
- Chosen: a folder for a layer plugin only inside the root, and only for the skills that the layer owns. Two layers may each own a skill of the same name, and their files must not collide. An override adds no folder, so a user who installs or removes a layer keeps the same file for a skill of chrisfls-stack.
- Chosen: one file per skill. The agent reads only what it needs, and saving an answer touches no other skill's file.
- Chosen: the reading lines give a command that prints the folder. An agent that only reads a path with a default in it may use the default, and never look at the variable.
- Lost: `<plugin that owns the skill>/<skill>.md` straight under `~/.config`, as the first draft had it. The stack's files would scatter over one folder per plugin, and no layer could move them together.
- Lost: one file for every skill, such as `~/.config/agent-settings.md`, with a section per skill. The user would edit one file, but each skill would read every other skill's settings, and a save could break another skill's section.
- Lost: the harness's own folder, such as `~/.claude/`, `~/.config/amp/` or `~/.codex/`. Each configurable skill would need the path for each harness from `skills/harnesses`, and a user who works in two harnesses would keep two copies that drift apart.
- Lost: `~/.config` first, then the harness's folder as a fallback. There would be two places to look and to explain, for no case that the first one misses.

In Claude Code, a layer plugin sets the variable with a `SessionStart` hook in a file of its own, which its manifest names. A run of a small plugin with such a file beside `hooks/hooks.json` showed that both take effect. ⚠️ Not checked: that a variable from the shell profile reaches the agent's commands in Amp, Codex, Antigravity and OpenCode.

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
- Chosen: `fixture: <name>` runs `evals/fixtures/<name>.sh` after the fixture repository. The run's `HOME` is a temporary folder and the agent's `XDG_CONFIG_HOME` is `$HOME/.config`, so the script writes the user's file there.
- Chosen: the script writes environment variables to `$HOME/.session-env`, which the `SessionStart` hook of the test copy passes on. A variable set in the run's shell profile, or under `env` in its Claude Code settings, reached none of 6 runs each.
- Lost: the example as a skill in `skills/`, even a hidden one. Every user would install it, and `check-sync.sh` would ask for its trigger and skip cases.
- Lost: a test of `override-skills` alone. It shows that an author finds the convention, not that an agent follows the settings.
- `skill-tests` itself is unchanged: the script's header documents both forms, and the skill already points there for the full formats.

## Where the defaults live

- Chosen: a `## Settings` section at the end of the configurable skill's body. In the change tests, Haiku at low effort reached `changelog-entry` through the layer's override and read the layer's settings and the user's file. It read a separate `references/settings.md` of defaults in 1 of 36 runs, even when the reading lines named the skill's own folder, so it asked for a file that had a default. With the defaults in the body, the same test passed 6 of 6.
- Lost: `references/settings.md` beside `SKILL.md`. It keeps the body short, but its name matches the override's settings file, and the agent skips it.

## Where the reading steps live

Each configurable skill carries the same few lines that say how to read its settings. `override-skills` gives those lines word for word, so a skill author copies them.

- Chosen, by the maintainer: the copied lines. They fit in about 800 characters, and only the example uses them for now.
- When a second skill adopts the convention, the reading steps move to a hidden shared skill that every configurable skill names, so they live in one place. Two copies are where the single-source rule starts to cost more than one more skill does.

## Every source is optional

The maintainer decided these after reading the drafts, which read as if a layer and the user's file were both needed.

- Three kinds of source can change or configure a skill: a public layer plugin, a private layer plugin, and the user's own file, public or private. Each is optional and needs none of the others. A user with no layer plugin and no file still gets a working skill, which asks only for a setting with no default.
- The maintainer called the sources interchangeable, so the user's file can change a step too, as an override can. An item that names no setting does so. Lost: settings only, which would leave a user with no layer plugin unable to change a step.
- A value that belongs to one person goes in that person's own configuration: their file, or a layer plugin that only they install. Everyone who installs a layer plugin can read it, so one that others install ships only what all its users share.
- Chosen: a value too private to ship in any plugin, such as one kept in a password manager or a shared drive, is copied into the user's file once and read from there. That source is no layer, so the copy hides no layer's later change.
- Lost: fetching such a value from its source on each use. Every run would need the source reachable and signed in, which an unattended run can't count on, and each fetch costs time.

## Provisional names

- `layered-skill-settings`, this change
- `CHRISFLS_STACK_CONFIG_ROOT`, the environment variable
- `## Settings`, the section of a configurable skill
- "Settings that stack", the section of `override-skills`, and its reference file, `layered-settings.md`
- `changelog-entry` and `team-changelog`, the example skills, and `evals/fixtures/skills/`, their folder
- `changelog-voice` and `changelog-moved-root`, the setup scripts, and `.session-env`, the file of variables that a setup script writes
