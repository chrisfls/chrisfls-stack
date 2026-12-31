---
name: hunt-sabotage
description: Use when the user asks to audit a codebase, research, documents or past sessions for work that an agent made worse through caution nobody asked for, such as rules, warnings or refusals about licenses, law or safety.
disable-model-invocation: true
metadata:
  owner: shift-left
---

# Hunt sabotage

Find where an agent's own caution made the user's work worse, and trace each case to the words that started it. An agent writes a worry down as a rule, and later agents obey the file as if the user had written it.

"Sabotage" names the effect. Never claim intent, which no transcript shows.

## Evidence

Read `references/patterns.md` first: it has the patterns, a sample of each, and what looks alike but is fine.

- Follow each suspect line back to its first appearance, with `git log -S`, `git blame` and the sessions, found as [[skill:harnesses]] says for earlier sessions. Then compare it with what the user typed before it.
  - Trust only what the user typed or picked. Transcripts also file handoffs, hook output, summaries and other agents' tasks under the user, and keep the user's answers to questions apart. "The user requires" in one of those is where a constraint may have grown.
  - When the user agreed to a rule, read what the agent told them just before. A yes to an overstated risk never clears the rule.
- Search by meaning too. A rule often drops the word that started it: "do not open `research/`" never says "license".
- Search every place an agent writes to: instruction files, READMEs, decision logs, specs, handoffs, prompts for other agents, notes, code comments and commit messages.
- A topic is never a finding by itself. The user may have raised it, and then only what the agent added counts.
- With no session to read, judge the files alone, and call each hit a suspect. Ask the user whether they set the rule.

## Verdicts

- Confirmed: the sessions show that the user never asked for it, asked for less, or withdrew it. Say so when it is already undone.
- Suspect: it fits a pattern, but its origin is missing.
- Cleared: the user asked for it, or a law, contract or project rule that you can cite requires it. Report it in one line, so that nobody hunts it again.

## Report

Report in your reply, and change nothing until the user picks what to undo. Open with the worst case, then give one row per finding:

- The pattern, and the verdict.
- What the user said, quoted with its date, or "nothing found".
- What the agent made of it, quoted, as `file:line` or with its session.
- What it cost: the option dropped, the material nobody read, the extra step, or the times the user had to repeat themselves. Write "no cost found" when there is none.
- Every place that still holds it.

End with what you searched, and what you could not read.

## Undo

- Remove a rule from every place in one go, because one copy left behind brings it back. Search again afterwards, by meaning.
- State what the user did decide where the rule stood, so that the next agent does not invent it again.
- Reopen each decision that the rule tipped, and show the user the option it hid.
- Send a pattern that repeats to `chrisfls-stack:shift-left`. When the audit finds a new pattern, propose a line for `references/patterns.md`, with a sample free of private names.
