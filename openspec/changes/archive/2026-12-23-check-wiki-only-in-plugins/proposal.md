# Check docs/ and the wiki only in plugins

## Why

`check-sync.sh` checks a repository and every submodule under it. Most of its plugin checks skip a repository that is not a plugin, but the two on `docs/` did not, so they held any repository with a `docs/` folder to this repository's own convention. In an ordinary app:

- `check-docs.sh` failed on each page with no `<!-- covers: ... -->` line.
- With `--fetch`, `publish-wiki.sh --check` failed because the app's wiki was not a copy of its `docs/`, and told the agent to run `publish-wiki.sh`, which would replace the wiki's pages and delete the rest.

## What changes

Both checks run only in a repository with `.claude-plugin/plugin.json`, as the skill size, README and context cost checks do.

## Impact

- `scripts/check-sync.sh` and the `documentation` spec. `check-docs.sh` and `publish-wiki.sh` do not change when run by hand.
- A repository that builds on this one is a plugin, so it keeps both checks.
- To undo it, revert the commits.
