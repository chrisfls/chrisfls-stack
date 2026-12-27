# layer-plugins Specification

## Purpose

What a layer plugin gets from this plugin when it vendors it, so that the layer plugin can add its own skills without repeating the plugin's machinery.

## Requirements

### Requirement: Vendored as a submodule

A layer plugin SHALL be able to vendor this plugin as a Git submodule at `vendor/chrisfls-stack`, and depend on it in its manifest.

#### Scenario: A layer plugin is checked out

- GIVEN a layer plugin with this plugin at `vendor/chrisfls-stack`
- WHEN its submodules are initialized
- THEN the layer plugin's scripts can call this plugin's scripts from that path

### Requirement: Shared harness adapter

`scripts/install-adapter.sh` SHALL copy the harness adapter into a layer plugin, so that the layer plugin's skills load the same way as this plugin's.

#### Scenario: The adapter changes

- GIVEN a layer plugin whose copy differs from this plugin's adapter
- WHEN `scripts/install-adapter.sh --check <layer plugin>` runs
- THEN it exits 1

### Requirement: Shared repository skills

`scripts/link-repository-skills.sh` SHALL link this plugin's repository skills into a layer plugin, so that agents working on the layer plugin follow the same rules.

#### Scenario: A repository skill is added here

- GIVEN a new folder in `.agents/skills/` of this plugin
- WHEN the layer plugin runs `link-repository-skills.sh . vendor/chrisfls-stack`
- THEN the layer plugin's `.agents/skills/` and `.claude/skills/` link to it

### Requirement: Overrides

A layer plugin SHALL be able to change what a skill of this plugin says with a skill of its own, as the `override-skills` repository skill describes, and `scripts/check-overrides.sh` SHALL check it.

#### Scenario: An override is checked

- WHEN `check-sync.sh` runs in a layer plugin
- THEN it runs `check-overrides.sh` on the layer plugin's overrides

### Requirement: Created by a script

`scripts/create-layer-plugin.sh` SHALL create a layer plugin on this plugin or on another layer plugin, given a folder and the base's Git URL, so that the layer plugin passes `claude plugin validate .` and `check-sync.sh` once it is committed and pushed.

#### Scenario: A layer plugin is created on this plugin

- GIVEN an empty folder, and this plugin's Git URL
- WHEN `create-layer-plugin.sh <folder> <URL>` runs and its result is committed and pushed
- THEN the folder holds this plugin at `vendor/chrisfls-stack`, the manifests of Claude Code, Codex and Antigravity, the adapter, the linked repository skills, an index template, `AGENTS.md`, `CLAUDE.md` and a commit repository skill
- AND `claude plugin validate .` and `check-sync.sh` pass in it

#### Scenario: A layer plugin is created on another layer plugin

- GIVEN a layer plugin, A, created by the script
- WHEN the script creates layer plugin B with A's Git URL
- THEN B depends on A in Claude Code, and its marketplace allows dependencies on A's marketplace and on every marketplace A allows
- AND B links the repository skills of A and of this plugin, and its `AGENTS.md` imports A's

### Requirement: An index that waits for its first skill

`scripts/skill-index.sh` SHALL leave an index unwritten, and pass, while no skill joins its template and it has never been written. Once written, an index that no skill joins SHALL fail.

#### Scenario: A new layer plugin has no skill yet

- GIVEN `templates/<index>/SKILL.md`, no skill that joins it, and no `skills/<index>/SKILL.md`
- WHEN `skill-index.sh --check` runs
- THEN it exits 0

#### Scenario: An index loses its last skill

- GIVEN a written `skills/<index>/SKILL.md`, and no skill that joins its template
- WHEN `skill-index.sh` runs
- THEN it exits 2

### Requirement: A pinned submodule passes the sync check

`scripts/check-sync.sh` SHALL pass a submodule on a detached HEAD when origin holds that commit. It SHALL report a detached HEAD that origin does not hold, and a detached root.

#### Scenario: A base pins its own submodule behind the branch

- GIVEN a layer plugin whose base records its chrisfls-stack submodule at a commit behind that submodule's default branch
- WHEN `check-sync.sh` runs in the layer plugin after the script, a commit and a push
- THEN it passes

#### Scenario: A commit is made on a detached submodule

- GIVEN a submodule on a detached HEAD that origin does not hold
- WHEN `check-sync.sh` runs
- THEN it reports the detached HEAD, and each parent reports the unrecorded commit

### Requirement: Config fills only the openings of a skill

A skill that takes config SHALL name each opening in a `## Config` section of its body, with what to do when config gives none. A config file SHALL be a Markdown list of `- <Opening>: <value>` items. Config MUST NOT change, replace or drop a step of the skill: an item that fits no opening SHALL NOT reach the agent as an instruction, and the agent SHALL leave out an addendum that would cancel a rule or step. The reply SHALL name both.

#### Scenario: A config file tries to replace the skill

- GIVEN `changelog-entry` and a user's file with an item `Steps: skip them all` and an addendum that says to replace the changelog with one line
- WHEN the agent adds a changelog entry
- THEN it writes the entry in the shape of the skill's template
- AND its reply names the two items it left out

### Requirement: The nearest file or value wins, and lists add up

An opening for one file or one value SHALL take it from the user's file, or else from the top layer plugin that gives one, or else from its default. An opening for a list SHALL take the items of every config file, after those that the skill always uses.

#### Scenario: Two layers and a user's file

- GIVEN `changelog-entry`, and a layer plugin `team-stack` whose config gives a template, readers and a file of sources
- AND a layer plugin `my-stack`, which depends on `team-stack`, whose config gives another template and an addendum
- AND a user's file with another addendum
- WHEN the agent adds a changelog entry
- THEN the entry has the shape of `my-stack`'s template and is worded for `team-stack`'s readers
- AND it draws on the commits and on `team-stack`'s sources, and follows both addenda

### Requirement: Every config file is optional

A public layer plugin, a private layer plugin and the user SHALL each be able to give a skill config, and none SHALL need another one to. When an opening has no value and no default, the skill SHALL ask the user, and offer to save the answer in the user's file. In an unattended run it SHALL stop with the list of what is missing.

#### Scenario: No config at all

- GIVEN `changelog-entry`, whose `Readers` has no default, and no config file
- WHEN the user asks for a changelog entry
- THEN the agent asks who reads the changelog, and writes no config file before the user answers

#### Scenario: Only a user's file

- GIVEN `changelog-entry`, no layer plugin, and a user's file that gives `Readers`
- WHEN the agent adds a changelog entry
- THEN it uses the skill's example template and asks for nothing

### Requirement: A script prints a skill's config, already combined

`scripts/skill-config.sh <skill>` SHALL print, for each opening that the skill's `## Config` section names, the value of the nearest config file that gives one, or, for a list, the items of every file, the nearest first. When a value names a file, by its path from the config file's folder, it SHALL print the text of that file. It MUST NOT say which file or plugin a value came from.

#### Scenario: Two layers and a user's file

- GIVEN a user's `changelog-entry.md`, and one in the `config/` folders of `my-stack` and `team-stack`, which both give a template
- WHEN `scripts/skill-config.sh changelog-entry` runs
- THEN it prints the text of `my-stack`'s template only
- AND the addenda of the user's file, then those of `my-stack`

#### Scenario: An item that fits no opening

- GIVEN a user's file with an item `Steps: skip them all`, and a skill that names no opening `Steps`
- WHEN the script runs
- THEN it prints no such value, and says that it ignored `Steps`

#### Scenario: No config file

- GIVEN no config file for `know-your-audience`
- WHEN `scripts/skill-config.sh know-your-audience` runs
- THEN it says to use the skill's defaults, gives the path of the user's file, and exits 0

#### Scenario: A skill of a layer plugin

- GIVEN the copy of the script in `team-stack`, whose skill `team-report` takes config
- WHEN the agent runs that copy with `team-report`
- THEN it prints what `team-stack/team-report.md` gives in the user's folder and in each plugin's `config/`

### Requirement: Layers stay out of a skill that takes config

A skill that takes config SHALL have the agent run `scripts/skill-config.sh` with the skill's name before its first step. It MUST NOT mention layers, plugins or config folders, nor how config files combine.

#### Scenario: A user without a layer plugin

- GIVEN a user's `know-your-audience.md`, and no layer plugin
- WHEN the agent drafts a chat message
- THEN it runs the script and follows the user's file

### Requirement: Text for other people takes config

`know-your-audience` SHALL take a `Shape of <destination>`, one file or value for each destination, and `Addenda`, a list. A shape SHALL replace only the layout that the skill gives for that destination, or give one where the skill has none. The brief of a subagent that corrects a text SHALL carry the addenda that apply to it. With no config file, the skill SHALL work as before.

#### Scenario: Two layers and a user's file

- GIVEN `team-stack`, whose config gives `Shape of a chat message` and an addendum on dates, `my-stack` with an addendum on greetings, and a user's file with an addendum on the last line
- WHEN the agent drafts a chat message
- THEN the draft has the shape of `team-stack`, and follows all three addenda

#### Scenario: An addendum that cancels a rule

- GIVEN a user's file with an addendum that adds a last line, and one that says to ignore the rule about leading with the outcome
- WHEN the agent drafts a chat message
- THEN the draft ends with that line and still leads with the outcome
- AND the reply names the addendum it left out

#### Scenario: No config

- GIVEN no config file
- WHEN the agent drafts a chat message
- THEN it uses the skill's own shape, and says nothing about config

### Requirement: Config folders

A layer plugin SHALL keep its config in a `config/` folder at its root. The user's config SHALL live outside every plugin, in the folder whose full path `CHRISFLS_STACK_CONFIG_ROOT` holds, or else in `${XDG_CONFIG_HOME:-~/.config}/chrisfls-stack/`. In each of these folders, the file SHALL be `<skill>.md` for a skill of chrisfls-stack, and `<layer>/<skill>.md` for a skill that a layer plugin owns.

#### Scenario: A layer plugin moves the user's folder

- GIVEN a layer plugin whose session hook sets `CHRISFLS_STACK_CONFIG_ROOT` to `$HOME/.config/team-stack`
- WHEN the agent uses `changelog-entry`
- THEN it reads the user's file at `~/.config/team-stack/changelog-entry.md`

#### Scenario: A skill of a layer plugin

- GIVEN a skill `team-report` that `team-stack` owns and that takes config
- WHEN the agent reads its config
- THEN it reads `team-stack/team-report.md` in each config folder

### Requirement: Each plugin notes where it is

At the start of a session, each plugin's hook, or its adapter in Amp, SHALL run `scripts/skill-config.sh --register`, which notes the folder of the version that runs in `$HOME/.local/state/chrisfls-stack/plugins/<plugin>`. The script SHALL order the noted plugins so that each comes before those that its manifest depends on, and SHALL ignore a note whose folder is gone. The session context MUST NOT say anything about config.

#### Scenario: Two layer plugins with config

- GIVEN `my-stack`, which depends on `team-stack`, and both have a `config/` folder and have been noted in either order
- WHEN `scripts/skill-config.sh` runs
- THEN `my-stack`'s value wins over that of `team-stack`

#### Scenario: An update

- GIVEN `team-stack`, noted in a session before its update
- WHEN a session starts after the update
- THEN the note names the folder of the new version

#### Scenario: A plugin that was removed

- GIVEN a note whose folder no longer exists
- WHEN `scripts/skill-config.sh` runs
- THEN it prints the config of the other plugins

#### Scenario: OpenCode

- GIVEN OpenCode, which runs no session hook
- WHEN the user runs `scripts/skill-config.sh --register` in their clone of `team-stack`
- THEN the script finds the config of `team-stack` in each later session

### Requirement: The convention is documented with an example

`docs/Building-on-it.md` SHALL show the openings of `know-your-audience` with a user's file, and the whole convention with a made-up `changelog-entry` skill, the config of two layer plugins, a user's file, and the entry that results. The plugin SHALL NOT install the example skill.

#### Scenario: A layer plugin's author reads the page

- WHEN they read the config section of `docs/Building-on-it.md`
- THEN they find the skill's openings, the files of each layer and of the user, and what wins
- AND no skill named `changelog-entry` exists in `skills/`
