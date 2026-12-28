## RENAMED Requirements

- FROM: `### Requirement: A document lists its provisional names at its end`
- TO: `### Requirement: A document lists its temporary names at its end`

## MODIFIED Requirements

### Requirement: Names come from the user's words

An agent naming a thing SHALL use the word the user used for it, even when a text an agent wrote, such as a ticket, a plan or a session summary, uses another word. A name built on a word that agents wrote SHALL count as a name the agent invents, however widely the word has spread, until the user chooses that word, and SHALL be marked temporary when it names a new concept.

#### Scenario: A ticket uses another word than the user

- GIVEN the user asked for per-client settings layers, and an agent's ticket asks for a command that creates a client overlay
- WHEN an agent names the command
- THEN it names the command with the user's word

#### Scenario: Only agents used the word

- GIVEN the repository's docs, written by agents, call a kind of plugin an add-on, and the user has used no word for it
- WHEN an agent names a new command that creates one
- THEN it marks the command's name temporary

#### Scenario: The user's own word

- GIVEN the user asks for a function called remove_expired_sessions
- WHEN an agent writes it
- THEN it keeps that name and does not mark it temporary

### Requirement: Approval does not settle names

The `naming-things` skill SHALL tell the agent that when the user approves a design, syntax or plan the agent proposed, the names in it stay ones the agent picked, a syntax's keywords and tags included, and that each stays temporary until the user chooses that name itself.

#### Scenario: The user approves a syntax

- GIVEN the user said a docstring tag the agent proposed looks perfect
- WHEN the agent writes the design that uses the tag
- THEN the design lists the tag's name as temporary, with the names of the module and command the agent picked

### Requirement: A document lists its temporary names at its end

The `naming-things` skill SHALL tell the agent to end a document that brings in new names, such as a design or a spec, with one `## Temporary names` list of every temporary name in it, in place of a comment on each name, or with "None" under that heading when the user chose every name.

#### Scenario: A design with names the agent picked

- GIVEN the agent picked the names of a module and a command for a design
- WHEN it writes the design
- THEN the design ends with a `## Temporary names` list that holds both names

#### Scenario: The user chose every name

- GIVEN the user named everything a design brings in
- WHEN the agent writes the design
- THEN the design ends with a `## Temporary names` heading and "None" under it

### Requirement: A reminder after writing a design

The plugin SHALL remind the agent, in Claude Code, Codex and Amp, when a design document it wrote has no `Temporary names` heading with text under it. A `Provisional names` heading, as older designs call it, SHALL count too. A design document is `openspec/changes/<change>/design.md` outside `openspec/changes/archive/`, or a Markdown file under a `docs/` specs folder with "design" in its name. The reminder SHALL say that approval does not settle names, and to list each name the agent picked that the user has not chosen, or to write "None".

#### Scenario: A design without the section

- GIVEN the agent writes `docs/superpowers/specs/2026-01-01-parser-design.md` without a `Temporary names` section
- WHEN the write finishes, in Claude Code or Codex, or when the turn ends, in Amp
- THEN the agent gets the reminder, naming the file

#### Scenario: A design with the section

- GIVEN the agent writes `openspec/changes/add-parser/design.md`, which ends with `## Temporary names` and a list
- WHEN the write finishes, or the turn ends
- THEN the agent gets no reminder

#### Scenario: A design with the older heading

- GIVEN the agent edits `openspec/changes/add-lexer/design.md`, which ends with `## Provisional names` and a list
- WHEN the write finishes, or the turn ends
- THEN the agent gets no reminder

#### Scenario: Not a design

- GIVEN the agent writes `src/notes.md`, or a design under `openspec/changes/archive/`
- WHEN the write finishes, or the turn ends
- THEN the agent gets no reminder

### Requirement: One reminder across layer plugins

The plugin's adapter SHALL run the reminder after writing a design only in a plugin that holds `scripts/remind-temporary-names.sh`, so that a layer plugin's copy of the adapter, from `scripts/install-adapter.sh`, does nothing and fails nothing.

#### Scenario: A layer plugin without the script

- GIVEN a layer plugin whose `hooks/hooks.json` and `amp/index.ts` came from `scripts/install-adapter.sh`, and which has no `scripts/remind-temporary-names.sh`
- WHEN the agent writes a design without a `Temporary names` section
- THEN the layer plugin's hook exits 0 with no output, and the agent gets one reminder, from this plugin
