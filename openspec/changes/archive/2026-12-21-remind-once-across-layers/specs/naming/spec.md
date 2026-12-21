## ADDED Requirements

### Requirement: One reminder across layer plugins

The plugin's adapter SHALL run the reminder after writing a design only in a plugin that holds `scripts/remind-provisional-names.sh`, so that a layer plugin's copy of the adapter, from `scripts/install-adapter.sh`, does nothing and fails nothing.

#### Scenario: A layer plugin without the script

- GIVEN a layer plugin whose `hooks/hooks.json` and `amp/index.ts` came from `scripts/install-adapter.sh`, and which has no `scripts/remind-provisional-names.sh`
- WHEN the agent writes a design without a `Provisional names` section
- THEN the layer plugin's hook exits 0 with no output, and the agent gets one reminder, from this plugin
