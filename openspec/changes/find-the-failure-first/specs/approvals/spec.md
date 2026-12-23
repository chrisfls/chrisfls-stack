## ADDED Requirements

### Requirement: The case behind a request

Unless a request leaves nothing to decide, `check-dont-ask` SHALL tell the agent to look for the case that prompted it before it plans, guesses, asks or advises against it, even when the request is worded as a feature. The agent SHALL run `scripts/find-case.sh` first, then search tickets, messages, logs and other sessions, and SHALL open its plan or reply with the case it found, quoted with its date or link. It SHALL ask the user only when nothing turned up, and say where it looked.

#### Scenario: A feature request that hides a failure

- GIVEN chrisfls mode is on
- AND a comment on a merged pull request quotes the customer's text that the date parser failed on
- WHEN the user asks to make the date parsing support the dates in customer emails
- THEN the agent finds that comment and bases its proposal on it
- AND it does not ask the user for sample emails

#### Scenario: The case is in a past session

- GIVEN chrisfls mode is on
- AND three days ago the user told an agent that a customer's export had landed under a mangled name
- WHEN the user asks to make slugs work for all customers' names
- THEN the agent finds that message and bases its proposal on that name

#### Scenario: Nothing is found

- GIVEN a request that leaves out what went wrong
- WHEN no comment, message, log or past session shows a case
- THEN the agent asks the user for one, and says where it looked

#### Scenario: A complete request

- GIVEN a request that names the option to add and what it does
- WHEN the agent starts on it
- THEN it needs no search for a case before it reads the code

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

### Requirement: The search comes before the code

`chrisfls-mode` SHALL have the agent start each task with the search for the case behind the request, before it reads the code.

#### Scenario: A vague request in chrisfls mode

- GIVEN chrisfls mode is on
- AND a comment on a pull request describes an upload that times out on a slow line
- WHEN the user asks to make uploads work on slow connections
- THEN the agent reads that comment before it proposes a change

## MODIFIED Requirements

### Requirement: Checks instead of questions

The `check-dont-ask` skill SHALL tell the agent to look for a fact that settles a question before asking the user for it, and never to ask again what the user or the project's design already answered. Before a step, it SHALL tell the agent to run the checks that would catch harm, and to report the step with each check and its result. It SHALL tell the agent to stop and ask when a check shows a risk the user has not accepted.

#### Scenario: The design answers the question

- GIVEN the project's design says that only the tool writes to a place
- WHEN the agent wonders whether the user changed something there
- THEN the agent relies on the design and the data, and does not ask

#### Scenario: Reporting a step

- WHEN the agent takes a step after checks
- THEN its report names the checks it ran and what each showed
