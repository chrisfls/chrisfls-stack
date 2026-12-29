## ADDED Requirements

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

## MODIFIED Requirements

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

### Requirement: The rules are read again after a summary

The text that `setup-stack` writes SHALL have the agent read the skills it names again after each summary of the conversation, and say in each summary, with their names, that it must.

#### Scenario: A long conversation

- GIVEN the user chose the recommended settings in `setup-stack`, and the agent read `continue-if-safe`
- WHEN the agent writes a summary of the conversation to continue from
- THEN the summary tells it to read `continue-if-safe` and the other skills of the text again before it goes on

## REMOVED Requirements

### Requirement: continue-if-safe is listed

**Reason**: it names `chrisfls-mode`, which this change removes.

**Migration**: "continue-if-safe is in the skill list" replaces it.

### Requirement: ask-before-notifying is listed

**Reason**: it names `chrisfls-mode`, which this change removes.

**Migration**: "ask-before-notifying is in the skill list" replaces it.

### Requirement: The search comes before the code

**Reason**: it names `chrisfls-mode`, which this change removes.

**Migration**: "The search precedes the code" replaces it.
