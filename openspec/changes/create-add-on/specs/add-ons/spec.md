## ADDED Requirements

### Requirement: Created by a script

`scripts/create-add-on.sh` SHALL create an add-on on this plugin or on another add-on, given a folder and the base's Git URL, so that the add-on passes `claude plugin validate .` and `check-sync.sh` once it is committed and pushed.

#### Scenario: An add-on is created on this plugin

- GIVEN an empty folder, and this plugin's Git URL
- WHEN `create-add-on.sh <folder> <URL>` runs and its result is committed and pushed
- THEN the folder holds this plugin at `vendor/chrisfls-stack`, the manifests of Claude Code, Codex and Antigravity, the adapter, the linked repository skills, an index template, `AGENTS.md`, `CLAUDE.md` and a commit repository skill
- AND `claude plugin validate .` and `check-sync.sh` pass in it

#### Scenario: An add-on is created on another add-on

- GIVEN an add-on, A, created by the script
- WHEN the script creates add-on B with A's Git URL
- THEN B depends on A in Claude Code, and its marketplace allows dependencies on A's marketplace and on every marketplace A allows
- AND B links the repository skills of A and of this plugin, and its `AGENTS.md` imports A's

### Requirement: An index that waits for its first skill

`scripts/skill-index.sh` SHALL leave an index unwritten, and pass, while no skill joins its template and it has never been written. Once written, an index that no skill joins SHALL fail.

#### Scenario: A new add-on has no skill yet

- GIVEN `templates/<index>/SKILL.md`, no skill that joins it, and no `skills/<index>/SKILL.md`
- WHEN `skill-index.sh --check` runs
- THEN it exits 0

#### Scenario: An index loses its last skill

- GIVEN a written `skills/<index>/SKILL.md`, and no skill that joins its template
- WHEN `skill-index.sh` runs
- THEN it exits 2
