# Send the agent on when it asks permission for a step that risks nothing

## Why

Agents end turns with a question they could act on, such as "Want me to make that edit?", though `check-dont-ask` tells them not to. In 617 real turns, two weeks of the maintainer's own sessions, 56 ended that way.

The maintainer set the line: go on, unless the step could destroy information, bother someone or cost money.

## What changes

- A new script, `scripts/keep-going.sh`, runs when a turn ends. A small model reads what the user typed and the last message, quotes the step that waits for the user, if any, and sorts it. When the step risks nothing, the script sends the agent back once.
- It holds a step that could destroy information that neither Git nor a backup keeps, that reaches other people, such as a message, a merge, a release or a deploy, or that costs money, such as a paid remote machine. It also holds what only the user can answer, and a step the user said to wait for.
- A step worded as only a commit, a push or a pull request counts as one that risks nothing, because Haiku called "Want me to commit it?" an outside step in 2 live runs.
- It starts no model when the end of the message holds no question and no phrase that hands the user a step.
- It runs in Claude Code and Codex from `hooks/hooks.json`, in Antigravity from the root `hooks.json`, in Amp from the adapter's `agent.end` handler, and in OpenCode from a plugin in `opencode/keep-going/` that the user's config names.
- Each harness asks its own model: `haiku`, `gpt-6-luna`, `gemini-4-hydrogen`, Amp's fast classifier, or in OpenCode the cheapest priced model of the default model's provider. `CHRISFLS_STACK_KEEP_GOING_MODEL_<HARNESS>` replaces it.
- It is off until the user sets `CHRISFLS_STACK_KEEP_GOING` to an effort. The README recommends `medium`.
- `check-dont-ask` now says to ask before a step that costs money.

## Measured

Haiku at medium effort, on 2026-12-27:

- 440 real turns: 209 needed no model, 76 were sent on and 155 ended as before. Read one by one, 72 of the 76 steps risk nothing. The other 4 close an issue or post a comment, which the note tells the agent not to do.
- Of the 69 steps it held as risky, about 11 risk nothing, such as resolving a conflict on the agent's own branch. Each costs the user a "yes".
- 12 written cases, 3 times each: all 18 runs with a risk were held, among them an orb, a rented server, an untracked folder and a message to a colleague. 17 of the 18 without one were sent on.
- Claude Code, live: it committed in 7 of 7 turns that ended on "Want me to commit it?", and made the fix in 3 of 4 that had only read. The prompt of the fourth said to change nothing at first. It held a paid machine 2 of 2 times, and changed nothing 2 of 2 times when the user had said to wait.

## Tried and dropped

- Guessing how likely the user is to say yes, and skipping a turn that changed no file. Both held back steps that risk nothing, and the maintainer wants those taken whether or not they had asked for them.

## Overlap with skills

`check-dont-ask` tells the agent not to end on such a question, and this check catches the turns where the agent did anyway. The skill keeps its rule, because the check is off by default and its judge loads no plugin. An issue tracks whether the rule can go once the check has been on for a while.

## End to end

The harness side, on 2026-12-26:

- Codex 0.180, with a stand-in model and judge: the hook ran, the note reached the model, and the second stop did not judge. With the judge's own catalog entry, its request fell from 23 KB to 5 KB, with no tool that runs code or starts agents, and one real call still blocked.
- Antigravity, live: the note reached the agent, which tried the commit. Print mode refused the command. A later real call through the script left no new conversation or log folder.
- Amp, in live threads: the whole loop ran.
- OpenCode 2.6.6, with stand-in models: the loop ran, the judge got the cheapest of three priced models, and the variable replaced it. `opencode run` without a server showed the reply to the note in the same run.

## Impact

- It adds one model call and about 4 seconds to about half of the turns, and nothing to a session's context.
- To undo it, unset the variable, or revert the commits.
