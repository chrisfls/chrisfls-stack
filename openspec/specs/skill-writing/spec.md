# skill-writing Specification

## Purpose

How agents word the lines of a skill, so that a reader takes each one a single way.

## Requirements

### Requirement: A line reads one way

The `writing-skills` repository skill SHALL have the agent name, in each skill line it writes, who acts, on what and when, as pattern 15 of `ai-writing-patterns` says, and write the object out instead of "it" or "each one". It SHALL have the agent move a condition that sits in a trailing purpose into the "if" clause. Before each commit, the agent SHALL reread each new line under its parent and fix what reads two ways or clashes with its parent.

#### Scenario: A sub-bullet about what a run leaves in place

- GIVEN a bullet that tells the agent to stop the processes it started and remove the worktrees and temporary files it created
- WHEN the agent drafts a sub-bullet that makes it list in its final reply what it left in place
- THEN the sub-bullet names the processes, VMs, worktrees and files, not "each one"

#### Scenario: A condition in a trailing purpose

- GIVEN a sub-bullet that tells the agent to ask whether to start a stopped app again, "for the user to test by hand"
- WHEN the agent rereads the sub-bullet under its parent
- THEN the "if" clause holds the condition, such as "if you stopped an app and the user will test it by hand"
- AND no purpose clause at the end carries it

### Requirement: A rule covers its class

The `writing-skills` repository skill SHALL have the agent word a new rule for the class of cases it covers, and not in the terms of the request or example that prompted it.

#### Scenario: A request that names one case

- GIVEN a request for a rule that names one case, such as a client project's pull requests and the user's own repositories
- WHEN the agent writes the rule
- THEN the rule names the class the case belongs to, such as a text's organization and a personal repository
- AND the request's case appears at most as an example

### Requirement: A skill teaches concepts

The `writing-skills` repository skill SHALL have the agent write a skill that teaches the concept and leaves how to use it, and in what order, to the agent that reads it. It SHALL allow steps only where `references/skill-content.md` says to keep them, such as where their order prevents harm that no later step undoes.

#### Scenario: A skill on reviewing migrations

- GIVEN a request for a skill on what to look for when reviewing database migrations
- WHEN the agent drafts its body
- THEN the body says what makes a migration risky and why
- AND it holds no numbered steps

### Requirement: The user hears about input a skill never asks for

The `writing-skills` repository skill SHALL have the agent write, in a skill that accepts input it never asks for, that the agent tells the user once that they can give it.

#### Scenario: Pronouns the agent must not ask for

- GIVEN a request for a skill that uses a person's pronouns only when their profile states them or the user gives them, and never asks for them
- WHEN the agent drafts the skill
- THEN the skill has its agent tell the user once that they can give pronouns
- AND it still never asks for them

### Requirement: Start from the failure behind a request

The `writing-skills` repository skill SHALL have the agent search the user's past sessions for the failure behind a request to change a skill, before it chooses the change, even when the request is worded as a feature. The agent SHALL ask the user for an example, or advise against the change, only when the search finds no case.

#### Scenario: A feature request that hides a failure

- GIVEN the user asks to make a skill support links, less than an hour after an agent using that skill mishandled one
- WHEN the agent starts on the change
- THEN it finds that session, reads which line of the skill caused the failure, and replays the user's request as the change test

#### Scenario: No failure is found

- GIVEN no past session shows a failure behind the request
- WHEN the agent has searched the past sessions
- THEN it asks the user for an example before it advises against the change
