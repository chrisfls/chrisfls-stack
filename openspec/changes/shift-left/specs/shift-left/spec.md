# shift-left Specification

## Purpose

How the `shift-left` skill moves the check for a mistake that agents repeat to the place where it runs earliest, and which fix it prefers in each destination.

## ADDED Requirements

### Requirement: Route each fix to the destination that holds its knowledge

The `shift-left` skill SHALL have the agent choose the destination of a fix before it picks a level: a project's code, the user's own config, a check, or the agent stack. It SHALL have the agent read only the reference of that destination before it proposes the fix.

#### Scenario: A mistake in a project's code

- GIVEN an agent that keeps calling a helper that the project's code already uses in about 30 files
- WHEN it runs the `shift-left` skill
- THEN it reads the project's reference and proposes a ratchet in that project, not a rule in the stack

#### Scenario: A preference the user repeats

- GIVEN a user who has to repeat the same preference in every session
- WHEN the agent runs the `shift-left` skill
- THEN it reads the user's config reference and writes the rule into the user's own config, not into a shared plugin

#### Scenario: A skill that a plugin ships

- GIVEN a skill of an installed plugin that gave the agent wrong steps
- WHEN the agent runs the `shift-left` skill
- THEN it reads the agent stack reference and opens one issue per class in the plugin's repository

### Requirement: Ratchet a pattern that already exists

When a repeated mistake is a pattern that the project's code already contains, the `shift-left` skill SHALL have the agent propose a ratchet in that project instead of a prose rule: a lint rule in CI that bans the pattern, a checked-in ignore list of the existing hits that may only shrink, and a throwaway migration skill with the before, the after and how to move between them. The skill MUST say to delete the migration skill once the list is empty.

#### Scenario: Agents keep writing a pattern the code already has

- GIVEN an agent corrected for using a deprecated helper that 40 files already call
- WHEN it runs the `shift-left` skill
- THEN it proposes a lint rule banning the helper, an ignore list of the 40 existing hits, and a migration skill with the before, the after and the steps

#### Scenario: The ignore list is empty

- GIVEN a ratchet whose ignore list has no entries left
- WHEN the agent applies the `shift-left` skill
- THEN it deletes the migration skill and keeps the lint rule

#### Scenario: The pattern is new

- GIVEN a mistake whose pattern the code does not contain yet
- WHEN the agent runs the `shift-left` skill
- THEN it proposes a plain lint rule or test, with no ignore list or migration skill

### Requirement: Quote the request that led to the mistake

The issue, pull request or change that the `shift-left` skill has the agent open for a class of mistakes SHALL quote the request that led to the mistake, in the words of the session where it happened, so that the change test of the fix can replay it.

#### Scenario: A correction that follows a request

- GIVEN a user who asked an agent "fix the date format on the invoices page and ship it", and the agent pushed to the default branch instead of opening a pull request
- WHEN the user corrects it and the agent runs the `shift-left` skill
- THEN the issue it drafts quotes "fix the date format on the invoices page and ship it" as the request that led to the mistake

### Requirement: Sharpen before adding or enforcing

For a mistake that agents repeat, the `shift-left` skill SHALL have the agent remove the cause first, then sharpen the rule that covers the mistake or get it to the agent at the right moment, then write a new rule only when none covers it. It SHALL allow a permission, script or hook that blocks the mistake only for a strong reason, such as harm that no later step undoes, or a sharpened rule that still failed.

#### Scenario: A rule that loaded and did not hold

- GIVEN a rule that the agent read before it made the mistake, that nobody has sharpened yet, and a mistake that is easy to undo
- WHEN the agent runs the `shift-left` skill
- THEN it proposes to make that rule clearer, move it or shorten the skill around it
- AND it proposes no hook or script

### Requirement: A ratchet has three parts

When a mistake repeats a pattern that a project's code already holds, the `shift-left` skill SHALL propose a lint rule in CI that bans the pattern, a checked-in list of the existing hits that may only shrink, and a temporary migration skill that is deleted once the list is empty.

#### Scenario: The pattern is in 30 files

- GIVEN a user who says that an agent called `open()` for the fourth time instead of the project's wrapper, as about 30 files already do
- WHEN the agent proposes the fix
- THEN it proposes the lint rule, the list and the migration skill
