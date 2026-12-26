## MODIFIED Requirements

### Requirement: The stated cost is measured on what the plugin loads now

`scripts/check-context-cost.sh` SHALL fail when the characters of the listed skills' frontmatter, the session context and the SessionStart entries of `hooks/hooks.json` moved more than 100 from the count that `README.md` records next to its figure, and `scripts/check-sync.sh` SHALL run it on each plugin. Its message MUST say to measure the cost, run `check-context-cost.sh --approve <tokens>` and update `docs/Context-cost.md`.

#### Scenario: A change makes the session note longer

- GIVEN a README whose figure was recorded at 1,836 characters
- WHEN a change makes the session note list the folder of each hidden skill, 2,952 characters in all
- THEN `check-sync.sh` fails, and its message says to measure the cost, run `check-context-cost.sh --approve <tokens>` and update `docs/Context-cost.md`

#### Scenario: A change adds a hook that runs when a turn ends

- GIVEN a README whose figure was recorded on what the plugin loads now
- WHEN a change adds a Stop hook to `hooks/hooks.json`
- THEN the count stays the same, and the check passes

#### Scenario: A small change

- GIVEN a README whose recorded count is within 100 characters of the current count
- WHEN `check-context-cost.sh` runs
- THEN it passes

#### Scenario: A plugin states no cost

- GIVEN a README without a `<!-- context-cost: <characters> characters -->` line
- WHEN `check-context-cost.sh` runs
- THEN it passes
