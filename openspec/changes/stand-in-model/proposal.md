# Test the plugin in each harness with a stand-in model

## Why

Issue #154 asks which checks that call a real model could use a stand-in, a local server that answers in the model's place. Such a check costs nothing, needs no sign-in and gives the same result each time. Until now, each session that wanted one wrote a throwaway server for one harness.

What the investigation found:

- Checks that need no real model: whether the session context and the project's `AGENTS.md` arrive, which skills the list shows and hides, the path a refused hidden skill gets, and the whole loop of Keep going.
- Harnesses that accept a local server: Claude Code, Codex, Antigravity and OpenCode. Amp calls its models from its own servers.
- One script serves all four, because they call four APIs that differ only in the shape of the request's path and the answer.
- Only a real model shows what the model decides: whether a skill triggers, whether an agent follows a text, and whether the judge of Keep going sorts a message well.

## What changes

- `scripts/stand-in-model.py` answers from a file of rules, and keeps each request it got.
- `scripts/harness-test.sh` runs those checks in the four harnesses, in temporary home folders, in about 20 seconds.
- `harness-parity` asks for that script in place of canary prompts sent by hand to real models. The canary check that users run after an install stays.
- `writing-scripts` allows a test to start a harness with the stand-in.

## Impact

- Adds the capability `harness-tests`, and changes a requirement of `instruction-loading`.
- The plugin's users see no change. The two scripts ship with the plugin, as every script does, and nothing in it runs them.
