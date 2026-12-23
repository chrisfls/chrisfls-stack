# Tell the user about what they can use

## Why

An agent can build something that works and never tell its user that it is there. A skill that drafts a directory of people accepted pronouns "when the user gives them" and forbade asking for them, and nothing told the user that they could give them. Its test passed, because the prompt already gave the pronouns. Issue #114 asks whether product code needs the rule too.

Tests with no rule answered that. Asked for a theme that a key switches, agents wrote a page that never mentions the key, in 6 of 6 runs. Asked for a new setting, 2 of 6 left it out of the README and the configuration file.

## What changes

- `writing-skills` has the agent say once that the user can give an input that the skill accepts but never asks for.
- `no-gold-plating` has the agent tell users about a feature where they would look for it.
- Both skills lose text to make room: `writing-skills` two reasons, a rule on tables and a note on a script, and `no-gold-plating` a line that repeats "Build the smallest change".

## Impact

- `.agents/skills/writing-skills/SKILL.md` and `skills/no-gold-plating/SKILL.md`.
- Agents that write code add a line of help, documentation or page text that the user did not ask for.
- Builds on the change `pareto-first`, which rewrites lines of `writing-skills`.
