# Claude Code

Claude Code's terminal or desktop app, on its own.

## Start a subagent with a model and thinking

- The Agent tool's `model` and `effort`. Extra high thinking is `xhigh`.

## Start an agent on a branch in a new worktree

- The Agent tool with `isolation: "worktree"`, briefed to switch to its branch.

## Move this thread to a new worktree

- `EnterWorktree`.

## Hand work to another thread

- Find the session with `ListAgents`, and send it a self-contained brief with `SendMessage`.
- A subagent this session started: `SendMessage` to its ID, which continues it with its context.
- `ListAgents` lists only running sessions. For one that is not running, give the user `claude --resume <session ID>` and the brief to send there.

## Archive this thread

- No tool archives a session. End the turn.

## Clean archived threads

- `<app>` is `claude-code`. It finds the sessions archived in the `/resume` picker or through the Agent SDK.
- ⚠️ Unverified: that it finds sessions archived in the desktop app.

## Lead child threads

- Start a child with the Agent tool and `run_in_background: true`. Its final report arrives on its own when it ends, so end the turn instead of polling.
- A child cannot message this session before it ends, so brief it to end its run with its question or blocker.
- Stop a child with `TaskStop`.

## Gather questions in one thread

- The questions file, because no thread here takes the user's answers for another one.

## Find earlier sessions on a ticket or branch

- Run `<the plugin's folder>/scripts/find-case.sh <word>...`, which prints what the user typed in them, or search the session transcripts under `~/.claude/projects/` yourself.

## Start a thread for a ticket

- Ask the user to start a session for it, with the name, and `claude --model <model> --effort <level> "<brief>"`.

## Name this thread after the ticket

- No step, because Claude Code names its sessions itself.

## Open a pull request

- `gh pr create --draft`.

## Wait for CI

- `gh pr checks <number> --watch`.

## Watch a pull request

- Claude Code has no tool that wakes on a new review. End the turn, and tell the user to start the rounds with `/loop 10m /chrisfls-stack:babysit <number>`.

## Run the app for the user to try

- Start it on this machine, and give the user its local URL.

## Show the user a page

- Open the file in the user's browser, such as with `open <file>` on macOS or `xdg-open <file>` on Linux.

## Sign in to a page

- A saved sign-in: the user's own Chrome through Claude in Chrome, or the desktop app's browser, as `claude-code-features.md` says.
- Claude Code has no secret prompt.

## Check that instruction files load

- The global file is `~/.claude/CLAUDE.md`. A project's file is `CLAUDE.md`. When it holds only `@AGENTS.md`, which imports the project's `AGENTS.md`, put the canary in `AGENTS.md`.
- Claude Code skips instruction files under a session's scratchpad folder, so run the check in a folder outside one.
