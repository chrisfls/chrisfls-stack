# Send the agent back to sort a step it left waiting for the user

## Why

Agents end turns with a question they could act on, such as "Want me to make that edit?", though `check-dont-ask` tells them not to. In 617 real turns, two weeks of the maintainer's own sessions, 56 ended that way.

The maintainer set the line: go on with a step that moves the work forward, settles a doubt or removes a block, unless it could destroy information, bother someone or cost a lot. A subagent, or a paid machine with a small or bounded cost, is fine. A pointless check is not.

## What changes

- A new script, `scripts/keep-going.sh`, runs when a turn ends. A small model only spots whether the message leaves a step waiting that the agent could take itself. If so, the script sends the agent back once.
- The note says that it comes from a hook, not from the user, approves nothing, and names `check-dont-ask` by its path. The agent sorts the step by that skill: it takes it, drops it, or asks again.
- `check-dont-ask` holds the whole line now: merges, releases, deploys and large or unbounded costs need approval, a small or bounded cost does not, and a step that gains nothing is dropped. The part on waiting for an event moved to a reference file.
- `ask-before-notifying` needs no approval for a message that reaches nobody but the user, such as a comment in a repository where they work alone.
- The script starts no model when the end of the message holds no question and no phrase that hands the user a step, and holds a message whose only open step is a merge, a release, a deploy or a purchase.
- It runs in Claude Code and Codex from `hooks/hooks.json`, in Antigravity from the root `hooks.json`, in Amp from the adapter's `agent.end` handler, and in OpenCode from a plugin in `opencode/keep-going/` that the user's config names.
- Each harness asks its own model: `haiku`, `gpt-6-luna`, `gemini-4-hydrogen`, Amp's fast classifier, or in OpenCode the cheapest priced model of the default model's provider. `CHRISFLS_STACK_KEEP_GOING_MODEL_<HARNESS>` replaces it.
- It is off until the user runs `keep-going on`, and off again with `keep-going off`. The choice is one file that every harness's hook reads, so it takes effect from the next turn, with no restart. While it is off, the script exits before it reads the turn.
- `CHRISFLS_STACK_KEEP_GOING` replaces the choice where it is set, such as `off` for one project.

## Measured

On 2026-12-27, Haiku at medium effort as the judge, and Sonnet at medium effort as the agent that gets the note. The agent said what it would do from the texts alone, and the results were read one by one.

- 440 real turns: 209 needed no model, 65 ended as before, and 166 went back to the agent.
- The agent took the whole step in 108 of the 166, a part in 44, dropped it in 7 and asked again in 7.
- It took no merge without asking, in any of the 166.
- An earlier version let the small model decide alone. It sent on 4 steps that close an issue or post a comment, and held about 11 that risk nothing. The agent took or split all of those 11.
- Claude Code, live: 11 of 11 sessions did the right thing. It committed 3 of 3, made a fix after only reading 2 of 2, dropped a pointless check 2 of 2, left a merge to the user 2 of 2, and changed nothing 2 of 2 when told to wait.

## Tried and dropped

- Letting the small model decide, by how likely a yes is, by whether the turn changed a file, or by the risk of the step. It sees too little of the work, and it erred both ways.

## Overlap with skills

The rules live only in `check-dont-ask` and the skills it names. The hook enforces them at the end of a turn. An issue tracks whether the rule against ending on a question can go once the check has been on for a while.

## End to end

The harness side, on 2026-12-26, with an earlier text of the note:

- Codex 0.180, with a stand-in model and judge: the hook ran, the note reached the model, and the second stop did not judge. With the judge's own catalog entry, its request fell from 23 KB to 5 KB, with no tool that runs code or starts agents, and one real call still blocked.
- Antigravity, live: the note reached the agent, which tried the commit. Print mode refused the command. A later real call through the script left no new conversation or log folder.
- Amp, in live threads: the whole loop ran.
- OpenCode 2.6.6, with stand-in models: the loop ran, the judge got the cheapest of three priced models, and the variable replaced it. `opencode run` without a server showed the reply to the note in the same run.

## Impact

- About half of the turns wait some 4 seconds for a small model, and 4 in 10 go back to the agent once.
- To undo it, run `keep-going off`, or revert the commits.
