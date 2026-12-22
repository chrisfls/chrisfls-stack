## ADDED Requirements

### Requirement: Approval does not settle names

The `naming-things` skill SHALL tell the agent that when the user approves a design, syntax or plan the agent proposed, the names in it stay ones the agent picked, a syntax's keywords and tags included, and that each stays provisional until the user chooses that name itself.

#### Scenario: The user approves a syntax

- GIVEN the user said a docstring tag the agent proposed looks perfect
- WHEN the agent writes the design that uses the tag
- THEN the design lists the tag's name as provisional, with the names of the module and command the agent picked

### Requirement: A document lists its provisional names at its end

The `naming-things` skill SHALL tell the agent to end a document that brings in new names, such as a design or a spec, with one `## Provisional names` list of every provisional name in it, in place of a comment on each name, or with "None" under that heading when the user chose every name.

#### Scenario: A design with names the agent picked

- GIVEN the agent picked the names of a module and a command for a design
- WHEN it writes the design
- THEN the design ends with a `## Provisional names` list that holds both names

#### Scenario: The user chose every name

- GIVEN the user named everything a design brings in
- WHEN the agent writes the design
- THEN the design ends with a `## Provisional names` heading and "None" under it

### Requirement: A reminder after writing a design

The plugin SHALL remind the agent, in Claude Code, Codex and Amp, when a design document it wrote has no `Provisional names` heading with text under it. A design document is `openspec/changes/<change>/design.md` outside `openspec/changes/archive/`, or a Markdown file under a `docs/` specs folder with "design" in its name. The reminder SHALL say that approval does not settle names, and to list each name the agent picked that the user has not chosen, or to write "None".

#### Scenario: A design without the section

- GIVEN the agent writes `docs/superpowers/specs/2026-01-01-parser-design.md` without a `Provisional names` section
- WHEN the write finishes, in Claude Code or Codex, or when the turn ends, in Amp
- THEN the agent gets the reminder, naming the file

#### Scenario: A design with the section

- GIVEN the agent writes `openspec/changes/add-parser/design.md`, which ends with `## Provisional names` and a list
- WHEN the write finishes, or the turn ends
- THEN the agent gets no reminder

#### Scenario: Not a design

- GIVEN the agent writes `src/notes.md`, or a design under `openspec/changes/archive/`
- WHEN the write finishes, or the turn ends
- THEN the agent gets no reminder
