# shipping-process Specification

## Purpose

How the shipping skills describe the way from a ticket or request to pushed branches and pull requests: what each stage must deliver and the rules it respects, with how to build the change left to the agent.

## Requirements

### Requirement: Shipping states deliverables, not steps

The `ship-task` and `ship-slice` skills SHALL state what each stage of shipping must deliver, in which order, and what makes each deliverable done, each written as a to-do, and SHALL leave how to produce the change to the agent. They MUST name a skill whose way is required, such as `ask-before-notifying`, as binding.

#### Scenario: Reading a shipping skill

- GIVEN `ship-task` or `ship-slice`
- WHEN a reader lists what it asks for
- THEN each item is a to-do that opens with a verb and says what makes it done, in a stated order
- AND a command appears only as an example, or where only one form works, such as the line another thread reads

#### Scenario: A large ticket

- GIVEN a ticket whose change is estimated at 800 changed lines
- WHEN the agent plans it with `ship-task`
- THEN the plan puts a documents branch before the code branches
- AND the agent waits for the user's approval of the plan before it starts an agent per branch

#### Scenario: A slice that opens a pull request

- GIVEN `ship-slice` with the `pr` flag
- WHEN the agent opens the slice's pull request
- THEN it opens it as `ask-before-notifying` says, as a draft that notifies no one the user did not ask for

### Requirement: A stack's one-way door comes late, unless the design needs it earlier

When a shipped change splits into several code branches, the plan SHALL put each part that a revert cannot undo, such as a migration that drops a column or deletes data, or a removed public interface, in a branch of its own. It SHALL place that branch among the last of the stack, and earlier when that is the better design, such as before the branches that rely on it.

#### Scenario: A large change that drops a column

- GIVEN a change of more than 500 lines that includes a migration that drops a column no other branch needs
- WHEN the agent plans its branches
- THEN the plan puts the migration in its own branch, after the branches that a revert undoes

#### Scenario: A deletion that later branches rely on

- GIVEN a change of more than 500 lines whose later code, such as an upsert that needs a unique index, relies on a migration that deletes duplicate rows
- WHEN the agent plans its branches
- THEN the plan puts the migration in its own branch, before the branches that rely on it

### Requirement: Say where each pull request stands

A final reply about work with an open pull request SHALL close with a line for each such pull request that gives its full URL, whether it can merge now, and what waits on the user, or that nothing does.

#### Scenario: A push to a pull request that conflicts

- GIVEN the user's open pull request conflicts with its base branch
- WHEN the agent pushes a change to its branch and ends the turn
- THEN the reply closes with the pull request's URL, that it conflicts, and what the user has to do next
