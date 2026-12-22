---
name: harnesses
description: Use when a step needs a harness's own tool, such as starting an agent or a thread, naming a thread, moving to a worktree, handing work to another thread, finding earlier sessions, opening a pull request, waiting for CI, running the app for the user to try, driving a browser or a desktop app, signing in to a page, or checking that instruction files load.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
---

# Harnesses

Find the harness you run in, then read only its file under `references/`. Each file has an entry for every operation below, under the same heading, except one that names another skill.

## Which harness you run in

Run `env | grep -E '^(AMP_ORB|CLAUDECODE|CLAUDE_CODE_ENTRYPOINT|T3CODE_|PASEO_|ORCA_|CODEX_|OPENCODE)'`, and take the first match:

- Amp: your system prompt names Amp, and you have tools such as `create_thread`. Read `references/amp.md`. `AMP_ORB` is set in an orb, and unset on a runner.
- Codex: your system prompt names Codex, you have tools such as `spawn_agent`, or `CODEX_THREAD_ID` is set. Read `references/codex.md`.
- Antigravity: your system prompt names Antigravity, and you have tools such as `invoke_subagent`. Read `references/antigravity.md`.
- OpenCode: `OPENCODE` is `1` or `OPENCODE_SESSION_ID` is set, or you have the `subagent` and `skill` tools. Read `references/opencode.md`.
- Claude Code in T3 Code: `CLAUDE_CODE_ENTRYPOINT` is `t3-code`, `T3CODE_THREAD_ID` is set, or you have `mcp__t3-code__*` tools. Read `references/t3-code.md`.
- Claude Code in Paseo: `PASEO_AGENT_ID` is set, or you have `mcp__paseo__*` tools. Read `references/paseo.md`.
- Claude Code in Orca: `ORCA_TERMINAL_HANDLE` or `ORCA_CLI_COMMAND` is set. Read `references/orca.md`.
- Claude Code on its own: `CLAUDECODE` is `1`, and nothing above matched. Read `references/claude-code.md`.

In any of the Claude Code harnesses, also read `references/claude-code-features.md` when one of its features is on, such as a browser tool, plan mode or a cloud session.

## Operations

- Start a subagent with a model and thinking
- Start an agent on a branch in a new worktree
- Move this thread to a new worktree
- Hand work to another thread, a child included
- Archive this thread, for [[skill:dispatch]]
- Lead child threads, for [[skill:orchestrate]]
- Find earlier sessions on a ticket or branch
- Start a thread for a ticket
- Name this thread after the ticket
- Open a pull request
- Wait for CI
- Watch a pull request
- Run the app for the user to try
- Drive a browser or a desktop app: see [[skill:browser-and-desktop]].
- Sign in to a page
- Check that instruction files load: read `references/canary-check.md` first.

## Rules for every harness

- Name a thread for a ticket `<ticket ID> · <short ticket title>`, and brief it with the user's request.
- Start every new thread on the model `chrisfls-stack:right-size-agents` picks.
- Where your harness has no tool that fits, ask the user which to use, and ask before installing one.
- Sign in only through a safe means that your harness's file names: a sign-in already saved for the user, or a secret prompt that hands the value to a tool or a file without it entering the conversation.
- Without such a means, stop and ask the user to sign in themselves.
- Never ask for a password, code or key in chat, and never print, log, commit or screenshot one.
- A CAPTCHA or a passkey prompt is the user's step. Hand it to them.
