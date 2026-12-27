# harness-tests Specification

## Purpose

How maintainers check what the plugin does in each harness without a real model.

## Requirements

### Requirement: A stand-in for the model

`scripts/stand-in-model.py` SHALL answer the model requests of Claude Code, Codex, Antigravity and OpenCode in place of a model, from a file of rules, and SHALL keep the body of each request. It SHALL listen only on the machine itself.

#### Scenario: A rule fits

- GIVEN a rule whose pattern is in the request, with a message or a tool call
- WHEN a harness sends the request
- THEN the harness gets that message or tool call as the model's answer
- AND the request's body is in the folder the script was given

### Requirement: The harness test starts no model

`scripts/harness-test.sh` SHALL run each supported harness that is on PATH, except Amp, with the plugin installed from the checkout and the stand-in in place of the model. It SHALL use temporary home folders and made-up keys, so that it neither reads nor changes the user's own setup. It SHALL name each harness that it skips, and exit 1 when a check fails or no harness ran.

#### Scenario: The session context stops arriving

- GIVEN a change after which `scripts/session-context.sh` prints nothing
- WHEN `scripts/harness-test.sh` runs
- THEN it fails for each harness that runs that script, and says which text did not arrive

#### Scenario: A hidden skill shows in a skills list

- GIVEN a hidden skill without the file that hides it in Codex
- WHEN `scripts/harness-test.sh` runs
- THEN it fails for Codex and names the skill

#### Scenario: Keep going is off

- GIVEN a turn that ends on an offer
- WHEN the test runs it with Keep going off, then on
- THEN the offer ends the first turn, and the second goes on after the hook's note

#### Scenario: A harness is missing from the machine

- GIVEN a machine without Codex
- WHEN `scripts/harness-test.sh` runs
- THEN it says that it skipped Codex, and tests the others

### Requirement: The harness test after a change to delivery

The `harness-parity` repository skill SHALL require `scripts/harness-test.sh` after a change to an adapter, a manifest, a hook, the session context or the loading of `AGENTS.md`, and a report that names the harnesses it did not test. It SHALL leave to a real model only what the model decides, such as whether a skill triggers.

#### Scenario: A hook changes

- GIVEN a change to `hooks/hooks.json`
- WHEN the maintainer finishes the change
- THEN the maintainer has run `scripts/harness-test.sh`, and reports Amp and each skipped harness as untested
