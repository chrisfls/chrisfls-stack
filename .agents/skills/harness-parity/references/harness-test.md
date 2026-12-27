# The harness test

A harness can skip an instruction file, a hook or the session note with no error. So a change to an adapter, a manifest, a hook, the session context or the loading of `AGENTS.md` ends with `scripts/harness-test.sh`, which installs the plugin from your checkout into temporary home folders and runs each harness there. Its header lists the checks.

- It skips a harness that is not on PATH. Get OpenCode 2 for one run with `npm install @opencode/cli` in a temporary folder, and put its `node_modules/.bin` on PATH. In your report, name each harness it skipped, and Amp, which it never runs.
- When a check fails, find out whether the harness dropped the text or changed how it writes it, before you change the plugin or the test. Read the request the harness sent.

## What can stand in for the model

| Harness | How it finds the stand-in | What it needs |
|---|---|---|
| Claude Code | `ANTHROPIC_BASE_URL` | Any `ANTHROPIC_API_KEY` |
| Codex | A provider under `model_providers`, with `wire_api = "responses"` | `-c` options on each command, because the judge of Keep going ignores the user's config |
| Antigravity | `GOOGLE_GEMINI_BASE_URL` | `"modelProvider": "gemini"` in `settings.json`, and any `GEMINI_API_KEY` |
| OpenCode | `baseURL` of a provider in `opencode.jsonc` | Nothing else |
| Amp | It cannot: Amp calls its models from its own servers. ⚠️ | |

## Adding a check

- Test with it whatever the plugin or the harness decides: which text reaches the model, which hooks run and what they send back, and what the plugin does after a given answer or tool call. Write the answer as a rule of `scripts/stand-in-model.py`.
- Leave to a real model, in `skill-test.sh`, what the model decides: whether a skill triggers, whether an agent follows a text, and whether the judge of Keep going sorts a message well.
- See each new check fail once on a copy of the plugin that you broke, because a check that looks for the wrong words passes for nothing.
- `codex debug prompt-input` and `agy plugin validate` show what those two harnesses find, without a session.
