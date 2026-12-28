# Call names the user has not chosen temporary

## Why

"Provisional name" is an odd term for a name that the agent picked and the user has not chosen. The maintainer chose "temporary name" instead.

## What changes

- `naming-things`, the marker in code, the heading that ends a design and the reminder after writing one say "temporary" instead of "provisional".
- `scripts/remind-provisional-names.sh` becomes `scripts/remind-temporary-names.sh`.
- The reminder still accepts a `Provisional names` heading, and `settle-names` still finds `provisional name` markers, because projects hold designs and code with the old word.

## Impact

- `skills/naming-things`, `skills/settle-names`, the `naming` spec, `hooks/hooks.json`, `amp/index.ts`, the README, the `harness-parity` reference on skill delivery, and the tests of `naming-things`.
- Layer plugins get the new script path with `scripts/install-adapter.sh`.
- `settle-names` keeps its name, which never held the word. Archived changes and old lines of `evals.jsonl` keep the old term.
- To undo it, revert the commits.
