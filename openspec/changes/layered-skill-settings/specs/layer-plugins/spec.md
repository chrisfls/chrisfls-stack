## ADDED Requirements

### Requirement: Settings declared by the skill

A skill whose settings differ by layer or by person SHALL name each setting, with its default or with "No default: ask", in a `## Settings` section of its body. Every settings file SHALL be a Markdown list of `- <Setting>: <value>` items that the agent reads. The `override-skills` repository skill SHALL give the lines that such a skill carries before its first step to read its settings.

#### Scenario: A skill author makes a skill configurable

- GIVEN a skill whose sections and voice differ by team
- WHEN its author follows `override-skills`
- THEN the skill has a `## Settings` section with a default for each setting or "No default: ask"
- AND the skill carries the reading lines before its first step

### Requirement: Layers set part of the settings

A layer plugin MAY set some of a skill's settings with an override whose difference names a settings file in the override's own folder. The skill SHALL read the defaults, then each named file from the lowest layer up, then the user's file. For each setting the last file that sets it SHALL win, and a list value SHALL replace the list below it.

#### Scenario: Two layers and the defaults

- GIVEN `changelog-entry` with the defaults `File: CHANGELOG.md` and `Sections: Added, Changed, Fixed`
- AND a layer's override whose settings file sets `Sections: Features, Fixes`
- WHEN the agent adds a changelog entry through the override
- THEN it writes to `CHANGELOG.md` under `Features` or `Fixes`, and under no default section

#### Scenario: No layer and no user's file

- GIVEN `changelog-entry` with its defaults, no override that names a settings file, and no user's file
- WHEN the agent adds a changelog entry
- THEN it writes to `CHANGELOG.md` under `Added`, `Changed` or `Fixed`
- AND it asks only for `Voice`, the one setting with no default

### Requirement: The user's settings file

The user's settings, when there are any, SHALL live in `${XDG_CONFIG_HOME:-~/.config}/<plugin that owns the skill>/<skill>.md`, outside every plugin, and SHALL win over every layer. The file SHALL hold only the settings the user chose.

#### Scenario: The user sets a value that a layer also sets

- GIVEN a layer that sets `Sections: Features, Fixes`, and a user's file that sets `Sections: Changes`
- WHEN the agent adds a changelog entry
- THEN it writes under `Changes` only

#### Scenario: The user changes a setting

- GIVEN a user's file that sets only `Voice`
- WHEN the user asks the skill to use `Changes` as its only section
- THEN the agent adds `Sections: Changes` to the user's file and leaves its other lines as they were
- AND it copies no default or layer value into the file

### Requirement: A missing setting is asked for

When a setting with no default has no value in any file, the skill SHALL ask the user for it, and offer to save the answer in the user's file. In an unattended run it SHALL write nothing, and stop with the list of missing settings.

#### Scenario: No file sets the voice

- GIVEN `changelog-entry`, whose `Voice` has no default, and no file that sets it
- WHEN the user asks for a changelog entry
- THEN the agent asks for the voice and offers to save it in the user's file
- AND it writes nothing to that file before the user answers

#### Scenario: An unattended run

- GIVEN the same skill and files, in an unattended run
- WHEN the run reaches the skill
- THEN the agent writes no settings file and no entry, and reports `Voice` as missing

### Requirement: The convention is documented with an example

`docs/Building-on-it.md` SHALL show the convention with a made-up `changelog-entry` skill, a layer's override that sets part of its settings, a user's file, and the settings that result. The example skill SHALL NOT be installed by the plugin.

#### Scenario: A layer plugin's author reads the page

- WHEN they read the settings section of `docs/Building-on-it.md`
- THEN they find the skill's Settings section, the override, the user's file and the merged result
- AND no skill named `changelog-entry` exists in `skills/`
