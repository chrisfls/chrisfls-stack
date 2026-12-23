## ADDED Requirements

### Requirement: Config fills only the openings of a skill

A skill that takes config SHALL name each opening in a `## Config` section of its body, with its kind and its default or "No default". A config file SHALL be a Markdown list of `- <Opening>: <value>` items, whose values may name files by their path from the config file's folder. Config SHALL fill the named openings and MUST NOT change, replace or drop a step of the skill. The agent SHALL leave out whatever else a config file says, and name it in its reply.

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

### Requirement: A script prints a skill's config

`scripts/skill-config.sh <skill> [<config folder>...]` SHALL print each config file of the skill, the user's first and then those of the folders in the order given, under the rules for combining them and for what to leave out. With no config file, it SHALL say so and give the path of the user's file. `scripts/install-adapter.sh` SHALL copy the script into a layer plugin, where it looks for `<layer>/<skill>.md`.

#### Scenario: Two layers and a user's file

- GIVEN a user's `know-your-audience.md`, and one in the `config/` folders of `my-stack` and `team-stack`
- WHEN `scripts/skill-config.sh know-your-audience <my-stack's folder> <team-stack's folder>` runs
- THEN it prints the rules, then the user's file, then that of `my-stack`, then that of `team-stack`

#### Scenario: No config file

- GIVEN no config file for `know-your-audience`
- WHEN `scripts/skill-config.sh know-your-audience` runs
- THEN it says to use the skill's defaults, gives the path of the user's file, and exits 0

#### Scenario: A skill of a layer plugin

- GIVEN the copy of the script in `team-stack`, whose skill `team-report` takes config
- WHEN the agent runs that copy with `team-report`
- THEN it prints `team-stack/team-report.md` of the user's folder and of each folder given

### Requirement: A skill that takes config runs the script first

A skill that takes config SHALL have the agent run `scripts/skill-config.sh` before its first step, with the config folders that the session context names, or with none. It MUST NOT repeat how config files combine.

#### Scenario: A user without a layer plugin

- GIVEN a user's `know-your-audience.md`, and a session context that names no config folder
- WHEN the agent drafts a chat message
- THEN it runs the script without a folder, and follows the user's file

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

### Requirement: The session context names each layer's config folder

At the start of a session, a plugin with a `config/` folder SHALL give a full path to it and the plugins whose config it wins over, which are those its manifest depends on. In Amp, whose user-level `AGENTS.md` may hold a copy of this text, the path SHALL stay the same when the plugin is updated, and lead to the config of the version that runs. A plugin without that folder SHALL print nothing about config.

#### Scenario: Two layer plugins with config

- GIVEN `my-stack`, which depends on `team-stack`, and both have a `config/` folder
- WHEN a session starts
- THEN its context names both folders, and says that `my-stack`'s config wins over that of `team-stack`

#### Scenario: A first turn in Amp before the plugins are ready

- GIVEN a user-level `AGENTS.md` that holds the session context of `team-stack`, copied before its last update
- AND a runner thread whose first turn starts before its plugins are ready
- WHEN the agent follows the path in that file once the plugins have loaded
- THEN it finds the config of the version that runs

#### Scenario: A later turn in Amp

- GIVEN the same file
- WHEN a turn starts with the plugins ready
- THEN the adapter adds nothing, because the file already holds the same text

#### Scenario: A plugin without config

- GIVEN a plugin with no `config/` folder
- WHEN a session starts
- THEN its session context is the same as before

### Requirement: The convention is documented with an example

`docs/Building-on-it.md` SHALL show the openings of `know-your-audience` with a user's file, and the whole convention with a made-up `changelog-entry` skill, the config of two layer plugins, a user's file, and the entry that results. The plugin SHALL NOT install the example skill.

#### Scenario: A layer plugin's author reads the page

- WHEN they read the config section of `docs/Building-on-it.md`
- THEN they find the skill's openings, the files of each layer and of the user, and what wins
- AND no skill named `changelog-entry` exists in `skills/`
