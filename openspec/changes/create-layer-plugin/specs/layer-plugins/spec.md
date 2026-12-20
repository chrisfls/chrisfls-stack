## ADDED Requirements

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
