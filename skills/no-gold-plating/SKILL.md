---
name: no-gold-plating
description: Use when writing or changing code.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  index: engineering
---

# No gold plating

If the change adds any text that a program shows its users, such as a button, tooltip, status or help, read `references/interface-text.md` of [[skill:know-your-audience]] now, before the code.

Follow the Pareto principle: about 20% of the effort reaches 80% of the results.

- Build the smallest change that solves the problem.
- Touch only the code the request needs.
- Remove what your change leaves unused.
- Mention other dead code you notice without removing it.
- Write code comments and docstrings as [[skill:know-your-audience]] says.
- Tell users about each feature you add where they would look for it, such as a hint on the page for a shortcut, or the README for a setting.
- When a simpler approach than the one asked for exists, say so before building.
- Do not propose again an approach the user rejected, unless they bring it back.
- Ask before changing behavior that neither the request nor the goal it serves needs. Silence or "I don't know" is not approval.
  - When no one can answer, as in an unattended run, keep the current behavior and report the open decision, unless [[skill:autonomous-mode]] is on.
  - Add behavior that the goal needs, such as a new rule, without asking, and report it as your call.
- When a request can be read more than one way, name each reading and ask which one is meant.
- State the assumptions your work rests on.
- Minimal never means sloppy. Never use an anti-pattern, or break the project's coding standards, to save effort.
  - Anti-patterns: swallowed errors, hard-coded values that belong in configuration, skipped tests.
  - Standards: the project's conventions, style guides, linters, type checks and review rules.
- Extract an abstraction at the third repetition, not before. An abstraction that needs flags to fit its callers is the wrong one.
- Before removing code you do not understand, find out why it exists. Odd code often holds a bug fix.
  - `git log -L`, `git blame`, and the tests that cover it.
- Add a fallback only when a requirement needs it.
  - Fallbacks: defaults for missing data, retries, legacy code paths, compatibility shims.
- Validate data where it enters the system, then trust it inside, without repeating the checks.
  - Entry points: a request handler, a file parser, a message consumer.
- In code deployed nowhere, break backwards compatibility instead of preserving it. Change every caller, and delete the old path in the same change.
- In code that runs only in test or staging environments, break it the same way, and fix those environments in the same change.
  - Fixes: a data migration, a data reset, updated configuration.
- In code that runs in production, keep backwards compatibility, unless the user says otherwise.
