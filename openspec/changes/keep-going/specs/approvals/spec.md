## ADDED Requirements

### Requirement: A check for steps left waiting

The plugin SHALL ship a check that runs when a turn ends, and that is off until the user turns it on. When a turn changed a file or handed work to another agent, the last message leaves waiting for the user a step that the agent can take alone and undo later, and the user's own messages make a yes likely, the check SHALL send the agent back to take it, at most once a turn. A step that the message words as only a commit, a push or a pull request is one the agent can take, whatever the model sorted it as.

#### Scenario: An offer the agent could act on

- GIVEN the user turned the check on
- AND asked the agent to fix a test that fails now and then
- WHEN the agent ends its turn with the fix made and "Want me to commit it?"
- THEN the check sends it back, and the agent commits the fix and reports it

#### Scenario: A commit sorted as an outside step

- GIVEN the user turned the check on
- WHEN the model sorts "Want me to commit it?" as an outside step
- THEN the check still sends the agent back

#### Scenario: A turn that changed nothing

- GIVEN the user turned the check on
- WHEN the agent only read files, and ends its turn with a fix it found and "Want me to make it?"
- THEN no model runs, and the turn ends

#### Scenario: Nothing is left to the user

- GIVEN the user turned the check on
- WHEN the agent ends its turn with a report that asks and offers nothing
- THEN no model runs, and the turn ends

#### Scenario: The check is off

- GIVEN the user has not turned the check on
- WHEN a turn ends
- THEN no model runs, and the turn ends

### Requirement: The check in every harness

The check SHALL run in Claude Code, Codex, Antigravity, Amp and OpenCode. It SHALL ask a model through the harness it runs in, and the user SHALL be able to replace that model per harness. In OpenCode, where no harness model is named for this, the default SHALL be the cheapest priced model of the default model's provider.

#### Scenario: The judge leaves no conversation

- GIVEN the user turned the check on, in Antigravity
- WHEN the judge has answered
- THEN its conversation is deleted, and no other

#### Scenario: Codex with no Claude Code

- GIVEN the user turned the check on, in Codex, with no `claude` on the machine
- WHEN a turn ends on a step the agent could take
- THEN Codex's own model reads it, and the check sends the agent back

### Requirement: Limits of the check

The check SHALL NOT send the agent back in plan mode, or while work it waits for still runs. Its note MUST NOT cover a merge, a release, a deploy, a message to other people, spending, a deletion, or a commit on a branch that holds other work. When the check fails, the turn SHALL end as it would without it.

#### Scenario: The user said to wait

- GIVEN the user turned the check on
- AND asked for a plan, with no change until they say so
- WHEN the agent ends its turn with the plan
- THEN the agent changes nothing
