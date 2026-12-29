# Design

## Route by destination, not by mistake

The old skill ordered its advice by level, then listed each destination inside the same steps. An agent fixing a project's lint still read the lines about the stack's skills, and the reverse.

The new skill asks one question first: where does the knowledge that would have prevented the mistake live? Then it reads only that destination's reference. The four destinations are the ones an agent can actually change: a project's code, the user's own config, a check, and the agent stack. A check is a destination of its own, because a linter, a permission or a hook is changed differently from a rule, and its cost falls on every session that loads it.

## Levels stay in the body

The four levels are short and every fix uses them, so they stay in `SKILL.md`. The destination references say only what changes for that destination.

## Pre-thinking stays in the body

The rules to think through before a fix apply to every destination: prose is the weakest check, name the object, quote the request, name the mistake the check must fail on, and name the rules to delete. They sit in the body, so an agent reads them whichever destination it picks.

## Attribution and license

The skill is still adapted from pstack's `correct`, which is MIT licensed. The attribution comment and the copied license move with it, and the credits table names the rename.

## Not changed

The procedure for an issue in a plugin's repository, and the ratchet's three parts, keep their wording. The change is where that advice lives, not what it asks for.

## Temporary names

- `references/project-code.md`, `references/user-config.md`, `references/checks.md` and `references/agent-stack.md`: file names picked here, not chosen by the maintainer.
- `shift-left`: the maintainer's name for the skill.
