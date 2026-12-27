# context-cost Specification

## Purpose

What the plugin says about its own context cost, and how that figure stays true as skills, the session context and hooks change.

## Requirements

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

### Requirement: Approving a measured figure

`check-context-cost.sh --approve <tokens>` SHALL write `<tokens>` into the README's one "about <tokens> input tokens" and record the current count, and SHALL refuse when the README has no record line or not exactly one such figure.

#### Scenario: The cost was measured

- GIVEN a README that fails the check
- WHEN the author runs `check-context-cost.sh --approve 1,100`
- THEN the README says "about 1,100 input tokens", records the current count, and the check passes

### Requirement: A budget for the stated cost

`check-context-cost.sh --approve <tokens>` SHALL refuse a figure above the budget that `README.md` records on a line `<!-- context-budget: <tokens> tokens -->`, and change nothing. Its message MUST say to hide a listed skill or shorten a description, and to raise the budget only when the maintainer agrees. A README without that line SHALL have no budget. This plugin's `README.md` SHALL set a budget of 1,000 tokens.

#### Scenario: A figure over the budget

- GIVEN a README with a budget of 1,000 tokens
- WHEN the author runs `check-context-cost.sh --approve 1,100`
- THEN it fails, the README is unchanged, and the message says to hide a listed skill or shorten a description

#### Scenario: A figure within the budget

- GIVEN a README with a budget of 1,000 tokens
- WHEN the author runs `check-context-cost.sh --approve 950`
- THEN the README says "about 950 input tokens" and records the current count

#### Scenario: A plugin with no budget

- GIVEN a README with a context-cost line and no budget line
- WHEN the author runs `check-context-cost.sh --approve 5,000`
- THEN the README says "about 5,000 input tokens"
