## ADDED Requirements

### Requirement: A check for steps left waiting

The plugin SHALL ship a check that runs when a turn ends, and that is off until the user turns it on. When the last message leaves waiting for the user a step that the agent can take alone and undo later, and the user's own messages make a yes likely, the check SHALL send the agent back to take it, at most once a turn. It SHALL run in every harness that lets the plugin act when a turn ends, which are Claude Code, Codex, Antigravity and Amp.

#### Scenario: An offer the agent could act on

- GIVEN the user turned the check on
- AND asked the agent about a test that fails now and then
- WHEN the agent ends its turn with a fix it found and "Want me to make it?"
- THEN the check sends it back, and the agent makes the fix and reports it

#### Scenario: Nothing is left to the user

- GIVEN the user turned the check on
- WHEN the agent ends its turn with a report that asks and offers nothing
- THEN no model runs, and the turn ends

#### Scenario: The check is off

- GIVEN the user has not turned the check on
- WHEN a turn ends
- THEN no model runs, and the turn ends

### Requirement: Limits of the check

The check SHALL NOT send the agent back in plan mode, or while work it waits for still runs. Its note MUST NOT cover a merge, a release, a deploy, a message to other people, spending, a deletion, or a commit on a branch that holds other work. When the check fails, the turn SHALL end as it would without it.

#### Scenario: The user said to wait

- GIVEN the user turned the check on
- AND asked for a plan, with no change until they say so
- WHEN the agent ends its turn with the plan
- THEN the agent changes nothing
