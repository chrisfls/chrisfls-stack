## ADDED Requirements

### Requirement: A fix reaches users and maintainers

`AGENTS.md` and `stack-principles` SHALL have an agent write the fix of an agent's mistake on both sides in one change: in a skill in `skills/`, and in the repository skill that covers the same step, if there is one. The agent SHALL do so even when the mistake was seen only in work on this repository. It MAY leave out `skills/` only for a mistake that no other project can have.

#### Scenario: A mistake that any project can have

- GIVEN an agent that left a pull request's title untrue after a push to this repository
- AND nobody has looked for the same mistake in users' projects
- WHEN an agent changes the stack to prevent it
- THEN it adds the rule to a skill in `skills/`, such as `keep-work-pushed`
- AND to `propose-changes`, which covers pull requests in this repository

#### Scenario: A mistake that only this repository can have

- GIVEN an agent that put a repository skill in the wrong folder
- WHEN an agent changes the stack to prevent it
- THEN it changes only the repository skill
