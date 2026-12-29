# A project's code

Read this when the mistake is in a project's code, such as a call to a helper it should not make. The project's own checks go through the project's own review, so the fix is a check in that code, not a rule in the stack.

## First look for the check that exists

- Find the project's linter, type checker, test runner and CI config.
- Extend the one that already runs on every change. Add a second tool only when none covers the concern, and say why in the proposal.

## A pattern the code does not repeat yet

- Add a plain lint rule or test that fails on the mistake.
- Make its message name the fix, such as the wrapper to call instead.

## A pattern the code already holds

Ratchet it. Propose all three parts, because each one alone fails:

- A lint rule in CI that bans the pattern, such as an ast-grep rule or the project's own linter.
- A checked-in ignore list of the existing hits. It may only shrink.
- A throwaway migration skill, not a note, because agents load skills. It states the before, the after and the steps between them.
  - Delete the migration skill once the ignore list is empty. Keep the lint rule.
  - It lives in the project's agent setup, where the agents of that project load it.

## Keep out of the project

- A rule in the project's instruction file, such as `AGENTS.md`, is prose. Add it only when no check can hold the line.
- A tool the project does not use yet is a new check, so read `checks.md` first.
