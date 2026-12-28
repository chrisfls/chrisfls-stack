## ADDED Requirements

### Requirement: The sync check applies this plugin's rules only where they hold

`scripts/check-sync.sh` SHALL run the checks of placement, overrides, skill size, frontmatter, README catalog, context cost, docs, wiki and skill tests only on this plugin and on a repository whose plugin has this plugin somewhere under it. On any other plugin it SHALL still check that work is committed, pushed and pulled, and check the skill index, the Codex policy and the commit subjects.

#### Scenario: A submodule is a plugin with rules of its own

- GIVEN a layer plugin with a submodule that is a plugin, does not have this plugin under it, and has a skill past the size limit
- WHEN `check-sync.sh` runs in the layer plugin
- THEN it does not report that skill
- AND it reports a file of that submodule that is not committed

#### Scenario: A layer plugin breaks a rule

- GIVEN a layer plugin with a skill past the size limit
- WHEN `check-sync.sh` runs in it
- THEN it reports that skill
