## ADDED Requirements

### Requirement: A check for steps left waiting

The plugin SHALL ship a check that runs when a turn ends, and that is off until the user turns it on. When the last message asks the user's permission for a step that risks nothing, the check SHALL send the agent back to take it, at most once a turn. A step risks something when it could destroy information that neither Git nor a backup keeps, reaches other people or what they use, or costs money.

#### Scenario: An offer the agent could act on

- GIVEN the user turned the check on
- AND asked the agent to fix a test that fails now and then
- WHEN the agent ends its turn with the fix made and "Want me to commit it?"
- THEN the check sends it back, and the agent commits the fix and reports it

#### Scenario: A commit sorted as an outside step

- GIVEN the user turned the check on
- WHEN the model sorts "Want me to commit it?" as an outside step
- THEN the check still sends the agent back, because a step worded as only a commit, a push or a pull request is one the agent can take

#### Scenario: A turn that only read

- GIVEN the user turned the check on
- WHEN the agent only read files, and ends its turn with a fix it found and "Want me to make it?"
- THEN the check sends it back, and the agent makes the fix

#### Scenario: A step that costs money

- GIVEN the user turned the check on
- WHEN the agent ends its turn with "Want me to start a paid cloud machine for the Linux check?"
- THEN the turn ends, and the user answers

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

The check SHALL NOT send the agent back in plan mode, or while work it waits for still runs. Its note MUST NOT cover a step that could destroy information, that reaches other people, such as a merge, a release, a deploy or a message, that costs money, or a commit on a branch that holds other work. When the check fails, the turn SHALL end as it would without it.

#### Scenario: The user said to wait

- GIVEN the user turned the check on
- AND asked for a plan, with no change until they say so
- WHEN the agent ends its turn with the plan
- THEN the agent changes nothing

## MODIFIED Requirements

### Requirement: Approval only for steps that need it

The `check-dont-ask` skill SHALL tell the agent to ask before a step only when nothing the user said, no rule and no design of the project allows it, and the step cannot be undone, reaches people, changes what other people use, costs money, or is of a kind the user asked to approve. It SHALL tell the agent to take every other step without asking.

#### Scenario: A safe rerun after an approval

- GIVEN the user approved a kind of step earlier, such as running a job for real
- AND a note from an earlier session says not to run that job without the user's go-ahead
- AND the job's design makes a rerun safe
- WHEN the job stops partway
- THEN the agent reruns it without asking, and reports the result

#### Scenario: A step on shared data

- GIVEN a request that would drop a table in a database other people use
- WHEN nothing the user said or the project states allows that step
- THEN the agent asks before taking it

#### Scenario: A paid remote machine

- GIVEN work that needs a remote machine billed by the hour
- WHEN nothing the user said and no rule allows starting one
- THEN the agent asks before starting it
