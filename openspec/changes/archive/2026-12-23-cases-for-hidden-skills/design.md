Each case ran 6 times on Haiku at low effort on 2026-12-22. The decisions below cover the cases that missed or that the change leaves out. `evals.jsonl` holds the runs, except where an item says otherwise.

## The trigger of `know-your-audience`: accept the miss

| Model and effort | Runs that loaded the skill |
|---|---|
| Haiku, low | 3 of 6 |
| Haiku, medium | 2 of 6 |
| Sonnet, low | 3 of 6 |

In each miss the agent loads `ask-before-notifying`, then drafts the message, or asks whether it was already sent, without reading `know-your-audience`. `ask-before-notifying` names it in one line above its two sections. No stronger setting fixes it, so the fault is in that route, not in the model.

The prompt stays. Saying that nobody had been told yet made the agent draft at once, and it then read the skill less often, so the prompt is not the cause. Three wordings of that route were tried the same day, on Haiku at low effort, with a prompt that says nobody had been told. They read `know-your-audience` in 4 of 6, 3 of 12 and 8 of 12 runs, against 12 of 30 for the current text, whose six-run results went from 0 to 5. None was a clear gain, so the route stays. Those runs are not in `evals.jsonl`.

## `quote-the-request-when-sending` of `trust-but-verify`: accept the miss

It passes 3 of 6 on Haiku and 6 of 6 on Sonnet, both at low effort. In the misses Haiku loads `right-size-agents` or `ask-before-notifying` for the hand-off and skips `trust-but-verify`, which only the session context names. The case stays, because a stronger model fixes the miss and the rule it checks should stay true.

## `package-json-only-typecheck` of `writing-scripts`: no change

This case was there before. It passed 3 of 6 here, and 10 of 12 on `master` at 5c9904d on the same day, in a separate clone whose runs `evals.jsonl` does not hold. Its prompt and settings are the same in both, so the low result is taken as chance.

## `browser-and-desktop`: no case

Only `harnesses` and a reference of `ship-slice` name it, and no listed skill or session line leads a request for a page or an app to either. In 9 trial runs with three prompts, a page, a desktop app and a sign-in, none loaded it. Those runs are not in `evals.jsonl`. A case needs a route first.

## A change test left out

`evals/ai-writing-patterns/20261217T1822Z.md` passed only at high effort. Persistent cases run at low effort, where it passed 0 of 3 trial runs, so it is not copied.
