# Remind once across layer plugins

## Why

`scripts/install-adapter.sh` copies `hooks/hooks.json` and `amp/index.ts` into each layer plugin, but not `scripts/remind-provisional-names.sh`. The copies' PostToolUse hook and Amp handler would call a script that the layer plugin does not have, and fail after every write. Copying the script too would remind the agent once for each installed plugin.

## What changes

- The PostToolUse hook in `hooks/hooks.json` runs the script only when the plugin has it, and otherwise exits 0 with no output.
- The Amp adapter registers its handler only when the plugin has the script.
- A layer plugin's copy of the adapter does nothing, so the agent gets one reminder, from this plugin.
