# Fix an agent's mistake on both sides, in the plugin and in this repository

## Why

Twice on 2026-12-22, the maintainer asked for a fix for something an agent had done wrong, and the agent put the rule only in a repository skill. No repository skill loads in users' projects, so the mistake went on there. Both times the maintainer had to say so:

- [#133](https://github.com/chrisfls/chrisfls-stack/pull/133) first told agents to find the case behind a request only in `writing-skills`.
- [#134](https://github.com/chrisfls/chrisfls-stack/pull/134) first told agents to correct a pull request's title and body after a push only in `propose-changes`. The investigation behind it had weighed a line in `keep-work-pushed`, which reaches any repository, and put it off until a case turned up outside the stack. It had looked for cases only in the stack's own repositories.

`AGENTS.md` already said that users never get the repository skills. Nothing said that a mistake seen only here is one that users' projects have too, and the single source of truth argued against writing the rule twice.

## What changes

- `AGENTS.md` says to fix what an agent did wrong on both sides, even if it was seen only in work on this repository. `AGENTS.md` loads in every session here, and the agent of #134 had not loaded `stack-principles`.
- `stack-principles` says what each side is, that no case from users' projects is needed, when the plugin's side may be left out, and that this is the one exception to the single source of truth.

## Impact

- Each fix of an agent's mistake costs a second look, at the side where nobody saw it, and often a second line to keep in step with the first.
- "What stays in AGENTS.md" moves, word for word, from `stack-principles` to its `references/agents-md.md`, which keeps the skill under 3,000 characters. Only an agent that changes `AGENTS.md` needs it.
- `correct` stays as it is. A line there, for an agent that starts from a user's correction, did not change where agents put the fix: 1 of 6 runs with it chose both sides, against 0 of 6 without.
