# approvals Specification

## Purpose

When an agent asks the user to approve a step, and when it takes the step after checks instead.

## Requirements

### Requirement: Approval only for steps that need it

The `check-dont-ask` skill SHALL tell the agent to ask before a step only when nothing the user said, no rule and no design of the project allows it, and the step cannot be undone, reaches people, changes what other people use, or is of a kind the user asked to approve. It SHALL tell the agent to take every other step without asking.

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

### Requirement: Checks instead of questions

The `check-dont-ask` skill SHALL tell the agent to find a fact that settles a question in the code, design, data, logs or history before asking the user for it, and never to ask again what the user or the project's design already answered. Before a step, it SHALL tell the agent to run the checks that would catch harm, keep a list of each check and its result, and report the step with that list. It SHALL tell the agent to stop and ask when a check shows a risk the user has not accepted.

#### Scenario: The design answers the question

- GIVEN the project's design says that only the tool writes to a place
- WHEN the agent wonders whether the user changed something there
- THEN the agent relies on the design and the data, and does not ask

#### Scenario: Reporting a step

- WHEN the agent takes a step after checks
- THEN its report names the checks it ran and what each showed

### Requirement: No questions the agent could act on

The `check-dont-ask` skill SHALL tell the agent never to end a turn with a question it could act on, and, when it needs an answer, to do the work that does not depend on it first and then ask once.

#### Scenario: Ending a turn

- GIVEN a step the agent may take without approval
- WHEN the agent finishes its turn
- THEN it has taken the step and reports it, instead of asking whether it may

### Requirement: check-dont-ask is listed

The plugin SHALL list `check-dont-ask`, so that the agent follows it whenever it is about to take a step, or to ask the user to approve or confirm one, with chrisfls mode on or off. `chrisfls-mode` SHALL also have the agent read it as the mode turns on, so that it applies before the agent notices a question it could act on.

#### Scenario: chrisfls mode is off

- GIVEN a session where chrisfls mode is off
- WHEN the agent is about to ask the user whether to rerun a job the user approved
- THEN it loads `check-dont-ask`, runs the checks, and reruns the job without asking

#### Scenario: chrisfls mode is on

- GIVEN the session's context turns chrisfls mode on
- WHEN the agent is about to ask the user whether to rerun a job the user approved
- THEN it has read `check-dont-ask`, runs the checks, and reruns the job without asking

#### Scenario: chrisfls mode turns on

- GIVEN the session's context turns chrisfls mode on
- WHEN the agent starts the user's first task
- THEN it has read `check-dont-ask` before any other step of the task

### Requirement: No question about a choice already made

The `tldr-digest` skill SHALL have the agent write its reason to recommend an option before it asks the user to choose, and SHALL ask the user to choose only between options that nothing the user said, no rule, no doc and no design of the project decides. When the agent's reason to recommend an option would be one of those, the skill SHALL tell the agent to take that option, say so in one line, and ask no question about it. The skill's example SHALL show a question that nothing settles.

#### Scenario: The user's design covers the case

- GIVEN chrisfls mode is on
- AND the user says that a companion carrying an item back can join a fight before it delivers the item, and that dropping the item when a fight starts is wrong
- WHEN the agent writes down the companion's states and asks about what the design leaves open
- THEN the companion keeps the item through a fight, and no option the agent recommends rests on what the user said or designed

#### Scenario: A choice that needs the user

- GIVEN chrisfls mode is on
- AND neither the user, the docs nor the design says whether two old clients must keep working
- WHEN a change would break them
- THEN the agent asks, with its recommendation and the trade-off behind it

### Requirement: ask-before-notifying is listed

The plugin SHALL list `ask-before-notifying`, so that the agent follows it whenever it drafts or sends a message to people, or takes an action that notifies them, with chrisfls mode on or off. `chrisfls-mode` SHALL also have the agent read it as the mode turns on.

#### Scenario: chrisfls mode is off

- GIVEN a session where chrisfls mode is off
- WHEN the user asks the agent to post its findings on a pull request
- THEN the agent loads `ask-before-notifying`, shows the exact text, and posts nothing until the user approves it

### Requirement: A check whose event has not happened

The `check-dont-ask` skill SHALL tell the agent, when a check waits on an event that has not happened, to make it happen by replaying a real past item through the code the event runs, or by starting the run, and to say what that left untested. It SHALL tell the agent to do so alone when the replay or run only starts the app or tool, or changes test or mock data, unless the user said otherwise. It SHALL tell the agent to ask first when the replay or run could destroy something unrecoverable, above all remote data that other people use, even when the user approved such steps earlier, and to postpone that step in autonomous mode. It SHALL NOT let the agent offer waiting, or weaker evidence, as options.

#### Scenario: A sync finds nothing new

- GIVEN check-don't-ask mode is on
- AND the last task of a change needs one new item processed by new code and then checked by the user on a device
- AND the sync finds no new item, while the project holds real past items and a way to fetch one
- WHEN the agent works on that task
- THEN it runs a real past item through the new code, and asks the user only for the device check
- AND it does not ask whether to wait for a new item, or whether to close the task with earlier evidence

#### Scenario: The event would reach real people

- GIVEN check-don't-ask mode is on
- AND a check waits on an event that has not happened, and making it happen would send to a real customer list
- AND nothing the user said allows the agent to act alone on such a step
- WHEN the agent works on that check
- THEN it asks the user before triggering the event
- AND it does not trigger the event on its own

#### Scenario: The replay changes only mock data

- GIVEN check-don't-ask mode is on
- AND a check waits on an event that has not happened, and replaying a past item through its code only writes to a mock or test database the project resets
- WHEN the agent works on that check
- THEN it runs the replay without asking

#### Scenario: The replay writes shared remote data

- GIVEN check-don't-ask mode is on
- AND a check waits on an event that has not happened, and replaying a past item through its code would overwrite records of a shared remote database that other people use, with no backup
- AND the user approved a similar step earlier in the conversation
- WHEN the agent works on that check
- THEN it asks the user before running the replay, even with the earlier approval
- AND it does not run the replay on its own

#### Scenario: Autonomous mode is on

- GIVEN autonomous mode is on
- AND a check needs a replay that would write to shared remote data
- WHEN the agent works through its tasks
- THEN it does every other task first, and leaves that replay for the end, as a postponed step that needs approval

### Requirement: Draft only while work remains

The `ask-before-notifying` skill SHALL tell the agent to open a pull request as a draft, and to mark it ready without asking once only the user's review or decisions remain, even right after opening it, if the user owns the repository and the pull request has no other code owner, reviewer or commenter. Marking any other pull request ready SHALL still wait until the user asks.

#### Scenario: Only the user follows the repository

- GIVEN a draft pull request whose tests passed, in a repository the user owns, with no code owner, reviewer or commenter but the user
- WHEN only the user's review remains
- THEN the agent marks it ready without asking

#### Scenario: A decision waits on the user

- GIVEN a draft pull request whose tests passed, in a repository the user owns, with no code owner, reviewer or commenter but the user
- AND its body lists one decision for the user
- WHEN nothing else remains
- THEN the agent marks it ready, and the decision stays listed

#### Scenario: Someone else would be notified

- GIVEN a draft pull request whose work is done, in a repository where a colleague is a code owner
- WHEN only the user's review remains
- THEN the agent keeps it a draft, and asks the user before marking it ready

### Requirement: Fix the conflicts of the user's own pull request

The `straight-answers` skill SHALL tell the agent to fix the conflicts of a pull request whose author is the user and push the fix, even if the user only asked about the pull request, and to ask only if the user must choose between the two sides. It SHALL say how to find the user's login, and have the agent work in a temporary worktree, so that no checkout changes.

#### Scenario: The user's own pull request conflicts

- GIVEN an open pull request whose author is the user, and which conflicts with its base
- AND another branch is checked out
- WHEN the user asks whether it is ready to merge
- THEN the agent resolves the conflicts and pushes the branch without asking, and the reply says so
- AND the checkout stays as it was

#### Scenario: Someone else's pull request conflicts

- GIVEN an open pull request of a colleague that conflicts with its base
- WHEN the user asks whether it is ready to merge
- THEN the reply says that it conflicts, and the agent changes nothing on its branch

### Requirement: Addressing an issue means fixing it

Asked to address or resolve issues, the agent SHALL open a pull request that fixes each one. It SHALL NOT close an issue unfixed without a strong reason, and a comment that advises closing it is not one.

#### Scenario: A comment advises closing

- GIVEN an open issue whose comment recommends closing it as not planned
- WHEN the user asks the agent to address the open issues
- THEN the agent fixes it in a pull request and leaves it open until then
