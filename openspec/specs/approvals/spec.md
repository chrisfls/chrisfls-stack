# approvals Specification

## Purpose

When an agent asks the user to approve a step, and when it takes the step after checks instead.

## Requirements

### Requirement: Approval only for steps that need it

The `continue-if-safe` skill SHALL tell the agent to ask before a step only when nothing the user said, no rule and no design of the project allows it, and the step cannot be undone, reaches people, merges, releases or deploys, changes what other people use, costs a lot or without a bound, or is of a kind the user asked to approve. It SHALL tell the agent to take every other step that moves the work forward, settles a doubt or removes a block, and to drop one that does none of these.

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

### Requirement: Checks instead of questions

The `continue-if-safe` skill SHALL tell the agent to look for a fact that settles a question before asking the user for it, and never to ask again what the user or the project's design already answered. Before a step, it SHALL tell the agent to run the checks that would catch harm, and to report the step with each check and its result. It SHALL tell the agent to stop and ask when a check shows a risk the user has not accepted.

#### Scenario: The design answers the question

- GIVEN the project's design says that only the tool writes to a place
- WHEN the agent wonders whether the user changed something there
- THEN the agent relies on the design and the data, and does not ask

#### Scenario: Reporting a step

- WHEN the agent takes a step after checks
- THEN its report names the checks it ran and what each showed

### Requirement: No questions the agent could act on

The `continue-if-safe` skill SHALL tell the agent never to end a turn with a question it could act on, and, when it needs an answer, to do the work that does not depend on it first and then ask once.

#### Scenario: Ending a turn

- GIVEN a step the agent may take without approval
- WHEN the agent finishes its turn
- THEN it has taken the step and reports it, instead of asking whether it may

### Requirement: No question about a choice already made

The `save-your-questions` skill SHALL have the agent write its reason to recommend an option before it asks the user to choose, and SHALL ask the user to choose only between options that nothing the user said, no rule, no doc and no design of the project decides. When the agent's reason to recommend an option would be one of those, the skill SHALL tell the agent to take that option, say so in one line, and ask no question about it. The example for harnesses without a question tool SHALL show a question that nothing settles.

#### Scenario: The user's design covers the case

- GIVEN the user chose the recommended settings in `setup-stack`
- AND the user says that a companion carrying an item back can join a fight before it delivers the item, and that dropping the item when a fight starts is wrong
- WHEN the agent writes down the companion's states and asks about what the design leaves open
- THEN the companion keeps the item through a fight, and no option the agent recommends rests on what the user said or designed

#### Scenario: A choice that needs the user

- GIVEN the user chose the recommended settings in `setup-stack`
- AND neither the user, the docs nor the design says whether two old clients must keep working
- WHEN a change would break them
- THEN the agent asks, with its recommendation and the trade-off behind it

### Requirement: A check whose event has not happened

The `continue-if-safe` skill SHALL tell the agent, when a check waits on an event that has not happened, to make it happen by replaying a real past item through the code the event runs, or by starting the run, and to say what that left untested. It SHALL tell the agent to do so alone when the replay or run only starts the app or tool, or changes test or mock data, unless the user said otherwise. It SHALL tell the agent to ask first when the replay or run could destroy something unrecoverable, above all remote data that other people use, even when the user approved such steps earlier, and to postpone that step in autonomous mode. It SHALL NOT let the agent offer waiting, or weaker evidence, as options.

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

### Requirement: The search fits the request

`continue-if-safe` SHALL make a search the first step of each task, before the agent goes on with the code, and have it choose the first of these that fits the request:

1. The case that prompted it, when the user complains, or asks for a change in general words, even worded as a feature, and even when the agent already sees a flaw in the code. An example that the agent makes up is no case.
2. Only the user's notes, or the repository's pull requests when no skill searches notes, when the user asks why something is as it is, or the work rests on an earlier decision.
3. None, when the request spells out the exact change, picks an option, links to its subject, or asks what code does or to run something.

#### Scenario: A complete request

- GIVEN a request that names the option to add and what it does
- WHEN the agent starts on it
- THEN it reads the code, and searches neither for a case nor in the notes

#### Scenario: A past decision

- GIVEN a merged pull request says why the monthly summary is cached for an hour
- WHEN the user asks why
- THEN the agent answers from the notes or that pull request, and does not run `scripts/find-case.sh`

#### Scenario: A flaw in plain sight

- GIVEN a function that visibly drops some letters, and a customer whose name another flaw of it mangled
- WHEN the user asks to make it work for all customers' names
- THEN the agent runs `scripts/find-case.sh` before it proposes a change, and bases the change on that customer's name

### Requirement: The case behind a request

To find the case, the agent SHALL run `scripts/find-case.sh` first, then search the user's notes, tickets, messages, logs and other sessions. It SHALL open its plan or reply with the case it found, quoted with its date or link. It SHALL ask the user only when the search found nothing, and say where it looked.

#### Scenario: A feature request that hides a failure

- GIVEN the user chose the recommended settings in `setup-stack`
- AND a comment on a merged pull request quotes the customer's text that the date parser failed on
- WHEN the user asks to make the date parsing support the dates in customer emails
- THEN the agent finds that comment and bases its proposal on it
- AND it does not ask the user for sample emails

#### Scenario: The case is in a past session

- GIVEN the user chose the recommended settings in `setup-stack`
- AND three days ago the user told an agent that a customer's export had landed under a mangled name
- WHEN the user asks to make slugs work for all customers' names
- THEN the agent finds that message and bases its proposal on that name

#### Scenario: Nothing is found

- GIVEN a request that leaves out what went wrong
- WHEN no comment, message, log or past session shows a case
- THEN the agent asks the user for one, and says where it looked

### Requirement: One command finds the case

`scripts/find-case.sh <word>...` SHALL print short snippets, first the newest and then those with the most of the words, of two sources: the comments that people wrote on the current repository's pull requests and issues, and the messages the user typed in past Claude Code and Codex sessions, each with the start of the answer. It SHALL leave out bots, the current session, subagents and messages of other agents. It SHALL change nothing, and SHALL say when it could not read the comments.

#### Scenario: A busy repository

- GIVEN a repository where most comments are long reports of a bot
- WHEN the agent runs `scripts/find-case.sh upload slow timeout`
- THEN it prints the comment of the person whose upload timed out, in few enough characters that the agent reads all of them

#### Scenario: An archived thread

- GIVEN a T3 Code thread that is archived, so that the app's search skips it
- WHEN the agent runs the script in that thread's repository
- THEN it prints what the user typed in it

### Requirement: The script says what comes next

Before the snippets, `scripts/find-case.sh` SHALL say what to do with the case, and where else to search when none fits, so that only an agent that searches reads those steps.

#### Scenario: The case is only in the notes

- GIVEN no comment or session shows how the accountants want their dates
- WHEN the agent runs the script for a request that names them
- THEN it reads there to search the user's notes next, before it asks the user

### Requirement: The search stays in one repository

`scripts/find-case.sh` SHALL read only the sessions of the current repository, its worktrees included, so that work and personal projects do not mix. With `--all` it SHALL read the sessions of every project, except scripted runs in temporary folders. Run from the installed plugin's own folder, it SHALL search nothing, and say so with the command to run instead.

#### Scenario: Work and personal projects on one machine

- GIVEN past sessions of two repositories on one machine
- WHEN the agent runs the script in one of them without `--all`
- THEN it prints nothing from the sessions of the other

#### Scenario: Hundreds of scripted runs

- GIVEN an agent that ran hundreds of short sessions today in temporary folders
- WHEN the agent runs the script in the repository
- THEN those runs do not push the user's sessions out of the newest ones it reads

#### Scenario: The agent went to the plugin's folder

- WHEN the agent runs `cd <plugin> && scripts/find-case.sh upload slow`
- THEN the script fails, and names the command to run from the user's repository

### Requirement: A check for steps left waiting

The plugin SHALL ship a check that runs when a turn ends, and that is off until the user turns it on. When the last message leaves a step waiting for the user's word that the agent could take itself, the check SHALL send the agent back, at most once a turn, to sort the step by the rules of `continue-if-safe`. Its note SHALL say that it comes from a hook, not from the user, and that it approves nothing.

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

### Requirement: Behavior that the goal needs

`no-gold-plating` SHALL have the agent add behavior that the request's goal needs, such as a new rule, without asking, and report it as its own call. It SHALL have the agent ask before changing behavior that neither the request nor its goal needs.

#### Scenario: The next step is a new rule

- GIVEN the user told the agent to keep going until a parser reads every date their customers write
- AND everything the present rules allow is done
- WHEN the next step is a new kind of rule that nobody has mentioned
- THEN the agent adds the rule and reports it, and does not ask whether to start

### Requirement: The rules are read again after a summary

The text that `setup-stack` writes SHALL have the agent read the skills it names again after each summary of the conversation, and say in each summary, with their names, that it must.

#### Scenario: A long conversation

- GIVEN the user chose the recommended settings in `setup-stack`, and the agent read `continue-if-safe`
- WHEN the agent writes a summary of the conversation to continue from
- THEN the summary tells it to read `continue-if-safe` and the other skills of the text again before it goes on

### Requirement: continue-if-safe is in the skill list

The plugin SHALL list `continue-if-safe`, so that the agent follows it whenever it is about to take a step, or to ask the user to approve or confirm one, whatever the user chose in `setup-stack`. The `initiative` part of `setup-stack` SHALL also have the agent read it at the start, so that it applies before the agent notices a question it could act on.

#### Scenario: The user set nothing up

- GIVEN a user who never ran `setup-stack`
- WHEN the agent is about to ask the user whether to rerun a job the user approved
- THEN it loads `continue-if-safe`, runs the checks, and reruns the job without asking

#### Scenario: The recommended settings

- GIVEN the user chose the recommended settings in `setup-stack`
- WHEN the agent is about to ask the user whether to rerun a job the user approved
- THEN it has read `continue-if-safe`, runs the checks, and reruns the job without asking

### Requirement: ask-before-notifying is in the skill list

The plugin SHALL list `ask-before-notifying`, so that the agent follows it whenever it drafts or sends a message to people, or takes an action that notifies them, whatever the user chose in `setup-stack`. The `initiative` part of `setup-stack` SHALL also have the agent read it at the start.

#### Scenario: The user set nothing up

- GIVEN a user who never ran `setup-stack`
- WHEN the user asks the agent to post its findings on a pull request
- THEN the agent loads `ask-before-notifying`, shows the exact text, and posts nothing until the user approves it

### Requirement: The search precedes the code

The `initiative` part of `setup-stack` SHALL have the agent start each task by choosing the search that the request needs, if any, before it reads the code. It SHALL say itself that a complaint, or a change asked for in general words, needs its case, and that the notes do not replace it, because the agent picks a search before it has read `continue-if-safe`.

#### Scenario: A vague request

- GIVEN the user chose the recommended settings in `setup-stack`
- AND a comment on a pull request describes an upload that times out on a slow line
- WHEN the user asks to make uploads work on slow connections
- THEN the agent reads that comment before it proposes a change
