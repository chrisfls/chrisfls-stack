## ADDED Requirements

### Requirement: Only a plugin's docs are checked

`scripts/check-sync.sh` SHALL run `check-docs.sh` and `publish-wiki.sh --check` only on a repository that holds `.claude-plugin/plugin.json`, because another repository's `docs/` and wiki follow rules of their own.

#### Scenario: An app with its own docs and wiki

- GIVEN an app with no `.claude-plugin/plugin.json`, a page in `docs/` with no covers line, and a wiki written by hand
- WHEN `check-sync.sh --fetch` runs on it
- THEN it reports nothing about `docs/` or the wiki

#### Scenario: A plugin whose wiki is out of date

- GIVEN a plugin whose wiki differs from the `docs/` of its default branch
- WHEN `check-sync.sh --fetch` runs on it
- THEN it fails and names each page that differs
