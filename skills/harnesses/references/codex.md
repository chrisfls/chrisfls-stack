# Codex

OpenAI's Codex CLI, with the plugin installed from `.codex-plugin/plugin.json`. Its subagent tools come from the `multi_agent` feature, on by default.

## Start a subagent with a model and thinking

- `spawn_agent` with `model` and `reasoning_effort`, which list the models it accepts. Leave both out to inherit this session's.
- Extra high thinking is `xhigh`. `max`, `ultra` and `persistent` are above it.
- Pass `fork_turns: "none"` for a fresh agent, with everything it needs in `message`.

## Start an agent on a branch in a new worktree

- Make the worktree with `git worktree add`, then `spawn_agent`, briefed to work only in that folder. ⚠️

## Move this thread to a new worktree

- Codex has no tool for it. Make the worktree with `git worktree add`, and ask the user to start Codex there with `codex -C <folder>` and the brief, or `codex fork` to keep this session's history. ⚠️

## Hand work to another thread

- `codex queue --thread <session ID or name> --message <brief> --resume`, with a self-contained brief.
- For an agent this session started, `send_message` or `followup_task` with its ID.

## Archive this thread

- `codex archive "$CODEX_THREAD_ID"`.
- ⚠️ Unverified: that a session can archive itself while it runs.

## Clean archived threads

- `<app>` is `codex`. Deleting a session also deletes its subagents' sessions, as the preview shows.

## Lead child threads

- Start each child with `spawn_agent`, then `wait_agent`, which returns when any child has news. Read what it says, and stop a child with `interrupt_agent`.
- `list_agents` lists the children still running.

## Gather questions in one thread

- Inside T3 Code or Paseo, whose `mcp__t3-code__*` or `mcp__paseo__*` tools you then have: as the same entry of `t3-code.md` or `paseo.md` says.
- Otherwise, the questions file, because no thread here takes the user's answers for another one.

## Find earlier sessions on a ticket or branch

- Run `<the plugin's folder>/scripts/find-case.sh <word>...`, which prints what the user typed in them, or search the session files under `${CODEX_HOME:-~/.codex}/sessions/` yourself. `codex resume` opens one by ID. ⚠️

## Start a thread for a ticket

- Ask the user to start a session for it with `codex -m <model> -c model_reasoning_effort=<level> "<brief>"`, from the repository's folder. ⚠️

## Name this thread after the ticket

- Ask the user to name the session, such as with `/rename <name>`, when they want it named. ⚠️

## Open a pull request

- `gh pr create --draft`.

## Wait for CI

- `gh pr checks <number> --watch`.

## Watch a pull request

- Codex has no tool that wakes on a new review. End the turn, and tell the user to run `$chrisfls-stack:babysit <number>` again after reviews arrive. ⚠️

## Run the app for the user to try

- Start it on this machine, and give the user its local URL.

## Show the user a page

- Open the file in the user's browser, such as with `open <file>` on macOS or `xdg-open <file>` on Linux.

## Sign in to a page

- Codex has no saved sign-in or secret prompt. ⚠️

## Check that instruction files load

- The global file is `${CODEX_HOME:-~/.codex}/AGENTS.md`. A project's file is `AGENTS.md`.
- `codex debug prompt-input "<text>"` prints what the model sees, without a model call. Search its output for the canaries. It does not run hooks, so it shows no session note: send the prompt in a real session for that, after trusting the plugin's hook in `/hooks`.
