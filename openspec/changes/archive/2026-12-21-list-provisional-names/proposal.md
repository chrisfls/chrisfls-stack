# List the provisional names of a design at its end

## Why

An agent proposed a syntax for a new tool, and the user said the syntax looked perfect. The agent then wrote a 696-line design that brought in dozens of names, and marked only three of them as provisional. `naming-things` had loaded before the design was written. The agent took the approval of the syntax for approval of every name in it, and the user had to point out that most names were still provisional.

`naming-things` asks for a `provisional name` comment on each invented name. A long document holds too many names for that, so the agent marked a few and stopped.

## What changes

- `naming-things` says that when the user approves a design, syntax or plan the agent proposed, its names stay ones the agent picked, a syntax's keywords and tags included.
- `naming-things` says that a document that brings in new names ends with one `## Provisional names` list, or "None" under that heading, in place of a comment on each name. One example line shows it, because a rule without an example did not stick in an earlier fix to this skill.
- A new script, `scripts/remind-provisional-names.sh`, reminds the agent after it writes a design document that has no such section. A design document is `openspec/changes/<change>/design.md`, outside the archive, or a Markdown file in a `docs/` specs folder with "design" in its name.
  - Claude Code and Codex run it from a PostToolUse hook in `hooks/hooks.json`.
  - Amp's adapter runs it on the files a turn changed when the turn ends, and sends the reminder once as a follow-up message.
  - Antigravity gets no hook. No source confirmed its tool names, or that it runs a PostToolUse hook, so the rule in `naming-things` alone covers it there.

## Impact

- `skills/naming-things/SKILL.md`, the `naming` spec, a new script, `hooks/hooks.json`, `amp/index.ts`, the README, `docs/Context-cost.md` and the `harness-parity` reference on skill delivery.
- The hook adds nothing to a session's context: it prints only after a write to a design document without the section. An agent that edits someone else's older design gets the reminder too, which is noise only when that design predates the rule.
- The per-name mark in the reply stays, for names outside documents.
- To undo it, revert the commits.
