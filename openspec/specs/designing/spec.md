# designing Specification

## Purpose

What an agent checks before it shows the user a design.

## Requirements

### Requirement: A design starts from what already exists

Before an agent chooses an approach for something to build, it SHALL search for existing tools that do the job, and offer adopting or extending the best one. It SHALL say what it searched for and which tools it looked at. When it cannot search the web, it SHALL say so.

#### Scenario: A tool already does the job

- GIVEN a request for a design that names no skill
- WHEN an existing tool does all or part of the job
- THEN the agent names that tool, and says whether to adopt it or what it lacks

#### Scenario: A small change follows a pattern

- GIVEN a small change that follows a pattern the project already has
- WHEN the agent makes it
- THEN it needs neither this search nor the check against the request

### Requirement: A design is checked against the user's own words

Before an agent shows a design, it SHALL reread the request at its source and list each requirement in the user's own words, with whether the design meets it and whether that was tried, and where, or only read. It SHALL open with what is not met or not proven.

#### Scenario: The design breaks a requirement

- GIVEN a request for a solution that works in every program, and a design that needs a plugin in one
- WHEN the agent writes the design up for the user
- THEN it names that conflict, or changes the design and says why

#### Scenario: A trial elsewhere

- GIVEN a result that was tried on a system where the user does not work
- WHEN the agent presents the design
- THEN it says where the result was tried, and that it is not proven where the user works

### Requirement: Others check an important design

For a design that is costly to build or hard to undo, the agent SHALL have two reviewers that do not see each other's work check it, one against the requirements and one against the facts. When other agents design for it, it SHALL put both checks in their briefs.

#### Scenario: Several agents design in parallel

- GIVEN a user who asks for competing designs from several agents
- WHEN the agent briefs them
- THEN each brief asks for the search and the check, and the agent runs both on the design it makes from theirs
