# Check only the plugins that follow these rules

## Why

A repository can hold a plugin that is not a layer plugin as a submodule, such as one kept next to the stack so that both are edited from one checkout. `check-sync.sh` ran every check of this plugin on it: it asked for a README catalog, a measured context cost and a test for each skill, none of which that plugin has. The check then failed for good, and hid the problems that mattered.

## What changes

- `check-sync.sh` runs the checks of this plugin's own rules only on this plugin and on layer plugins, which have this plugin somewhere under them.
- Any other plugin still gets the checks that hold for every repository: committed, pushed, pulled, a current skill index, the Codex policy and plain subjects.

## Impact

- Adds one requirement to `layer-plugins`. See the delta.
- A layer plugin whose submodule of this plugin is not checked out counts as another plugin until it is. `check-sync.sh` lives in that submodule, so a layer plugin that runs its own copy always has it.
