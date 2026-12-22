# generated-skills

## Purpose

Commands that write a skill from the user's own access, so that this plugin ships the method and never the data.

## ADDED Requirements

### Requirement: Team and people skills come from the user's own access

The `map-teams` command SHALL write a team map, a people directory, or both, from the sources the user can read, into a place the user chooses, and only after the user approves the draft.

#### Scenario: A user asks for a team map

- GIVEN a user signed in to their issue tracker and Git host
- WHEN they run `map-teams` and approve the draft
- THEN the skill is written where they chose, with its date and its sources

#### Scenario: A policy keeps the data out

- GIVEN an agreement that keeps company data out of the chosen place
- WHEN the command writes the skill
- THEN the skill says how to look the data up, and holds none of it

### Requirement: Private details stay out

The people directory SHALL hold only names, job titles, teams, work handles, contacts for each team, and pronouns that a person's own profile states.

#### Scenario: A source shows HR details

- GIVEN a source that shows a person's leave or pay
- WHEN the command drafts the directory
- THEN the draft leaves those details out

### Requirement: Refreshed in place

Running `map-teams` on a skill it wrote SHALL collect again from the recorded sources, show what changed, and keep the lines the user added.

#### Scenario: A team was retired

- GIVEN a team map with a line under "Kept by hand", and a team retired since
- WHEN the user runs the command again
- THEN it shows the retired team as a change, and leaves that line as it was
