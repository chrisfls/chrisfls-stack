## ADDED Requirements

### Requirement: A check for steps left waiting

The plugin SHALL ship a check that runs when a turn ends, and that is off until the user turns it on. When the last message leaves a step waiting for the user's word that the agent could take itself, the check SHALL send the agent back, at most once a turn, to sort the step by the rules of `check-dont-ask`. Its note SHALL say that it comes from a hook, not from the user, and that it approves nothing.

#### Scenario: An offer the agent could act on

- GIVEN the user turned the check on
- WHEN the agent ends its turn with a fix made and "Want me to commit it?"
- THEN the check sends it back, and the agent commits the fix and reports it

#### Scenario: A step that gains nothing

- GIVEN the user turned the check on
- WHEN the agent ends its turn with "Want me to read the file once more to be sure?"
- THEN the agent drops the step, and does not offer it again

#### Scenario: A step that needs approval

- GIVEN the user turned the check on
- WHEN the agent ends its turn with "Want me to open the issue and merge the pull request?"
- THEN the agent opens the issue, and asks again before the merge

#### Scenario: A question for the panel

- GIVEN the user turned the check on, in a project with a panel for questions
- WHEN the agent ends its turn with a question that only the user can settle
- THEN the check's note leaves where to ask it to the panel's rules, and the agent asks it once

#### Scenario: Nothing is left to the user

- GIVEN the user turned the check on
- WHEN the agent ends its turn with a report that asks and offers nothing
- THEN no model runs, and the turn ends

#### Scenario: The check is off

- GIVEN the user has not turned the check on, or turned it off
- WHEN a turn ends
- THEN no model runs, nothing joins the conversation, and the turn ends

### Requirement: One command to turn the check on or off

The plugin SHALL ship a `keep-going` command that turns the check on or off in every harness on the machine, from the next turn, with no file to edit and no restart. The choice SHALL last until the user changes it. The command SHALL stay out of the agent's skill list. An environment variable SHALL replace the choice where it is set, such as for one project.

#### Scenario: Opting in

- GIVEN the check is off, and a session is open
- WHEN the user runs `keep-going on` in it
- THEN the check runs at the end of the next turn, in that session and in every other harness on the machine

#### Scenario: Opting out

- GIVEN the check is on
- WHEN the user runs `keep-going off`
- THEN the check is off everywhere on the machine, and the agent says so

#### Scenario: Off in one project

- GIVEN the check is on, and a project sets `CHRISFLS_STACK_KEEP_GOING` to `off`
- WHEN a turn ends in that project
- THEN no model runs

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

The check SHALL NOT send the agent back in plan mode, while work it waits for still runs, or when all that waits is a merge, a release, a deploy or a purchase. When the check fails, the turn SHALL end as it would without it.

#### Scenario: The user said to wait

- GIVEN the user turned the check on
- AND asked for a plan, with no change until they say so
- WHEN the agent ends its turn with the plan
- THEN the agent changes nothing

### Requirement: A message that reaches only the user

The `ask-before-notifying` skill SHALL need no approval for a message that reaches nobody but the user, bots and agents, such as a comment on an issue in a repository of the user's where nobody else takes part.

#### Scenario: Closing note on the user's own issue

- GIVEN a repository of the user's where nobody else has taken part
- WHEN the fix for an issue has merged and the agent has a one-line comment for it
- THEN the agent posts the comment without asking

## MODIFIED Requirements

### Requirement: Approval only for steps that need it

The `check-dont-ask` skill SHALL tell the agent to ask before a step only when nothing the user said, no rule and no design of the project allows it, and the step cannot be undone, reaches people, merges, releases or deploys, changes what other people use, costs a lot or without a bound, or is of a kind the user asked to approve. It SHALL tell the agent to take every other step that moves the work forward, settles a doubt or removes a block, and to drop one that does none of these.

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

#### Scenario: Steps that cost money

- GIVEN work that could use a machine that costs cents and pauses when idle, or a cluster that costs thousands
- WHEN nothing the user said allows either
- THEN the agent starts the first without asking
- AND asks before the second
