# Leave the obvious out of interface text

## Why

Issue #111: an agent wrote the interface of a plugin for a game's map editor. Its status line said "Save to update the game", and its help said "Save the project (Ctrl+S) to update the game". Everyone who uses that editor knows this, and the maintainer had to ask for both lines to be removed.

The session shows two gaps:

- The agent wrote both lines as strings in code. `no-gold-plating` sends an agent to `know-your-audience` only for code comments and docstrings, and `know-your-audience` had no entry for interface text. The `hard-unslop` pass that followed was given the README and the docs, never the strings.
- `hard-unslop` would have kept both lines. It already cuts a statement whose obviousness shows in the text itself, such as "Reviewers can see the changed lines in the diff". It cannot tell that saving is old news to people who use the editor that the plugin adds to.

## What changes

- `know-your-audience` gets a destination, interface text, with its rules in `references/interface-text.md`: say only what this program adds to what the people who use it already know. Saving, undoing and scrolling are examples of what to leave out. Text for beginners, and text the agent was asked for, stay.
- `no-gold-plating` has the agent read those rules before it writes text that a program shows its users. Naming that text next to code comments and docstrings was too weak: 2 of 6 runs read the rules, against 5 of 6 with a line of its own.
- `hard-unslop` cuts what `interface-text.md` leaves out, in interface text only, and never restores it.
- Four lines of `know-your-audience` get shorter, to keep its body under the size limit. No rule is lost.

## Not in this change

The issue also proposed these:

- A pattern in `ai-writing-patterns` that overrides "Keep every fact". It changed nothing in tests, 0 of 14 runs: the agent does not recognize the statement as obvious, so it rarely opens the pattern.
- A rule in `unslop`, which stays as its source wrote it.
- A `hard-unslop` subagent for each interface text. The rules reach the agent while it writes, and one subagent per label costs more than it adds.

## Impact

- New capability `interface-text`. `writing-patterns` gains a requirement.
- Skills `know-your-audience`, `no-gold-plating` and `hard-unslop`.
- `hard-unslop` on documentation now usually drops a plan, such as "In March we plan to add", where it sometimes did before. `references/docs.md` already asks for that. A roadmap page keeps its plans.
