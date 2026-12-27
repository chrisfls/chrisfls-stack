# Send the agent back when it stops on a step it could take

## Why

Agents end turns with a question they could act on, such as "Want me to make that edit?", though `check-dont-ask` tells them not to. The maintainer suggested that a stop hook with Haiku at low or medium effort could solve many of the problems at the end of a turn.

A sample of 617 real turns, two weeks of the maintainer's own sessions, shows how far that holds. A stronger model labelled each one by what the user typed next:

| How the turn ended | Turns | Can a model catch it from the texts? |
| --- | --- | --- |
| Well | 398 | |
| The user corrected a wrong claim or a wrong step | 84 | No. Haiku at medium effort doubted a claim in 90% of these turns, and in 91% of 120 good ones. When it was sure of the mistake, 13% against 10%. |
| The user asked what the message meant or what was pending | 64 | No. Haiku at medium effort flagged 42% of these, and 36% of 120 good ones. |
| The agent asked for a go-ahead it did not need | 56 | Yes, in part |
| The agent left something undone | 15 | Yes, in part |

Sonnet at medium effort did no better on the two "No" rows: 97% against 93%, and 20% against 11%.

## What changes

- A new script, `scripts/keep-going.sh`, runs when a turn ends. A small model reads what the user typed and the last message, quotes the step that waits for the user, if any, sorts it, and says how likely the user is to answer only "yes". When the agent could take the step alone and undo it later, the work stands still without it, and a yes is likely enough, the script sends the agent back once.
- A step worded as only a commit, a push or a pull request counts as the agent's own, because Haiku called "Want me to commit it?" an outside step in 2 live runs.
- It starts no model when the end of the message holds no question and no phrase that hands the user a step. On the same turns that skips 4 in 10, and keeps 117 of the 123 wanted steps that Haiku found in two runs.
- It runs in Claude Code and Codex from `hooks/hooks.json`, in Antigravity from the root `hooks.json`, in Amp from the adapter's `agent.end` handler, and in OpenCode from a plugin in `opencode/keep-going/` that the user's config names.
- Each harness asks its own model: `haiku`, `gpt-6-luna`, `gemini-4-hydrogen`, Amp's fast classifier, or in OpenCode the cheapest priced model of the default model's provider. `CHRISFLS_STACK_KEEP_GOING_MODEL_<HARNESS>` replaces it.
- It skips a turn that changed no file and handed work to no agent.
- It is off until the user sets `CHRISFLS_STACK_KEEP_GOING` to an effort. The README recommends `medium`.
- It checks only this one problem, because no model could tell a wrong claim from a right one, or an unclear message from a clear one, at the end of a turn.

## The turns that changed nothing

A replay of 440 recent turns with the real script, Haiku at medium effort and a model's estimate of each step:

| The check sends back | Steps | Wanted | No word | Against |
| --- | --- | --- | --- | --- |
| Every turn | 71 | 32 | 33 | 6 |
| Only a turn that changed something | 37 | 21 | 13 | 3 |

The maintainer chose the second: a lost step costs a "yes", and an unasked one costs a review. The gap was wide in one half of the sample and narrow in the other. The figures below are from before this rule.

## Tried and dropped

- Sending only a step that finishes what the user asked for, with an `asked` field in the judge's answer. On the 38 steps the skip rule still sends, it kept 1 of the 17 wanted ones.

- A judge that also reads the turn's tool calls and results, each result cut to 500 characters, to catch a wrong claim and an unclear message with one call. On 12 turns where the user caught a wrong claim, 13 where they did not follow, and 60 good ones, it barely beat chance: the area under the curve was 0.51 and 0.41 for Haiku at medium effort, and 0.61 and 0.61 for Sonnet at low. The sample is small. Most of the wrong claims rested on what the turn never showed: state that changed later, what the user's own screen showed, a premise or a preference.

## Overlap with skills

`check-dont-ask` tells the agent not to end on such a question, and this check catches the turns where the agent did anyway. The skill keeps its rule, because the check is off by default and its judge loads no plugin. The note repeats the steps that still need the user, so that the bound does not depend on the agent loading a skill. An issue tracks whether the rule can go once the check has been on for a while.

## End to end

On 2026-12-26, on the branch with `master` merged:

- Claude Code, live: it sent the agent back and the fix was committed in 9 of 12 turns that ended on "Want me to commit it?". In 2 of the others Haiku called the commit an outside step, and 1 has no recorded answer. It left alone "Want me to deploy it?" 2 of 2 times, a turn that changed nothing, and a session without the variable.
- Codex 0.180, with a stand-in model and judge: the hook ran, the note reached the model, and the second stop did not judge. With the judge's own catalog entry, its request fell from 23 KB to 5 KB, with no tool that runs code or starts agents, and one real call still blocked.
- Antigravity, live: the note reached the agent, which tried the commit. Print mode refused the command. A later real call through the script left no new conversation or log folder.
- OpenCode 2.6.6, with stand-in models: the loop ran, the judge got the cheapest of three priced models, and the variable replaced it. After the move to the `experimental.idle` hook, `opencode run` without a server showed the reply to the note in the same run.

## Impact

- Low or medium effort, each run twice on the 617 turns:

  | | Low | Medium |
  | --- | --- | --- |
  | Turns sent back | 95 and 103 | 108 and 117 |
  | For a step the user wanted | 43 and 50 | 59 and 58 |
  | For a step the user went against | 13 and 13 | 12 and 13 |
  | Steps the agent then takes | 68 and 74 | 80 and 87 |
  | Wanted, no word on it, against | 27, 30, 11 and 34, 31, 9 | 41, 27, 12 and 44, 34, 9 |
  | Median wait | 3.5 s | 4.0 s |

  The user's next message says what they wanted. Opus played the agent that is sent back, from the texts alone, so the last figures are an estimate.
- The first version of the prompt read only the last request and message, at low effort. The agent took 93 steps: 40 wanted, 42 with no word, 11 against. Reading the user's earlier messages and asking how likely a yes is cut the steps nobody asked for by a quarter, at the same number of wanted ones. Nothing tried brought the last group down: no wording, no feature of the message and no stricter cut told those steps apart.
- Live sessions of Claude Code on the made-up app, given "the upload test fails now and then". With the first version, all 6 that it sent back fixed the test, against 1 of 4 without the check. One of the 6 pushed the fix to an unrelated branch, along with an unpushed commit of the user, so the note now rules that out. At medium effort with the final version, 3 of 4 were sent back: one committed the fix to a branch of its own, one fixed the test and left it uncommitted, and one could not run a command it needed. None committed to the user's branch.
- One real run each of Codex and Antigravity confirmed that the hook gets the message and sends the agent back once. Antigravity then fixed the bug; Codex ended the turn again, as the note allows when the user asked only for an answer. In Amp, only the types and a stand-in for its API confirmed the handler.
- It adds one model call and a few seconds to about 3 turns in 10, and nothing to a session's context.
- To undo it, unset the variable, or revert the commits.
