# layer-plugins Specification

## Purpose

What a layer plugin gets from this plugin when it vendors it, so that the layer plugin can add its own skills without repeating the plugin's machinery.

## Requirements

### Requirement: Vendored as a submodule

A layer plugin SHALL be able to vendor this plugin as a Git submodule at `vendor/chrisfls-stack`, and depend on it in its manifest.

#### Scenario: A layer plugin is checked out

- GIVEN a layer plugin with this plugin at `vendor/chrisfls-stack`
- WHEN its submodules are initialized
- THEN the layer plugin's scripts can call this plugin's scripts from that path

### Requirement: Shared harness adapter

`scripts/install-adapter.sh` SHALL copy the harness adapter into a layer plugin, so that the layer plugin's skills load the same way as this plugin's.

#### Scenario: The adapter changes

- GIVEN a layer plugin whose copy differs from this plugin's adapter
- WHEN `scripts/install-adapter.sh --check <layer plugin>` runs
- THEN it exits 1

### Requirement: Shared repository skills

`scripts/link-repository-skills.sh` SHALL link this plugin's repository skills into a layer plugin, so that agents working on the layer plugin follow the same rules.

#### Scenario: A repository skill is added here

- GIVEN a new folder in `.agents/skills/` of this plugin
- WHEN the layer plugin runs `link-repository-skills.sh . vendor/chrisfls-stack`
- THEN the layer plugin's `.agents/skills/` and `.claude/skills/` link to it

### Requirement: Overrides

A layer plugin SHALL be able to change what a skill of this plugin says with a skill of its own, as the `override-skills` repository skill describes, and `scripts/check-overrides.sh` SHALL check it.

#### Scenario: An override is checked

- WHEN `check-sync.sh` runs in a layer plugin
- THEN it runs `check-overrides.sh` on the layer plugin's overrides
