# OpenCode

OpenCode 2, with the plugin loaded from the user's `opencode.jsonc`, which names its `skills/` folder under `"skills"` and two files under `"instructions"`. Skills are loaded with the `skill` tool by their ID, or by an `@<skill>` mention in the user's prompt. Its tools include `subagent`, `shell`, `skill`, `question` and `execute`. The agent's shell has `OPENCODE=1` and `OPENCODE_SESSION_ID` set.

## Start a subagent with a model and thinking

- `subagent` with `agent` set to `general`, or `explore` for read-only searches, and `model` written `provider/model#variant`. Leave `model` out to inherit this session's, which is the right choice unless the user asks for one.
- ⚠️ The variant is the thinking level, and which variants a model has depends on its provider. `opencode models` lists the models.
- A subagent always runs in the background. Its result arrives as a `<background-result kind="subagent">` message, so give it a self-contained prompt and end the turn, or work on something else.

## Start an agent on a branch in a new worktree

- Make the worktree with `git worktree add`, then `subagent`, briefed to work only in that folder. ⚠️
- The user can start a session in a new worktree with `opencode --worktree <name>`, or `opencode run --worktree <name> "<brief>"` from a shell. ⚠️

## Move this thread to a new worktree

- Make the worktree with `git worktree add`, then run each shell command with `workdir` set to it, and give the file tools absolute paths there. ⚠️

## Hand work to another thread

- A subagent this session started: `subagent` with its `sessionID` and the new brief.
- Another session: `opencode run --session <session ID> "<brief>"` from the project's folder, with a self-contained brief. ⚠️ Unverified: that it reaches a session that a TUI has open.

## Archive this thread

- ⚠️ Unverified: a way to archive a session from inside it. `opencode session` can list, delete, export and import, but not archive, so end the turn instead. Never delete a session to get it out of the list.

## Clean archived threads

- `<app>` is `opencode`. It reads OpenCode 2's database. Deleting a session also deletes its subagents' sessions.

## Lead child threads

- Start each child with `subagent`, and brief it to end its run with its question or blocker.
- Each time a child goes idle, its result arrives as a `<background-result kind="subagent">` message. Never sleep or poll for it. Answer a child by calling `subagent` again with its `sessionID`.

## Gather questions in one thread

- Inside T3 Code or Paseo, whose `mcp__t3-code__*` or `mcp__paseo__*` tools you then have: as the same entry of `t3-code.md` or `paseo.md` says.
- Otherwise, the questions file, because no thread here takes the user's answers for another one.

## Find earlier sessions on a ticket or branch

- `opencode session list` lists the top-level sessions of the current project, newest first. `opencode session export <session ID>` prints one as JSON, which you can search for the ticket or branch. ⚠️

## Start a thread for a ticket

- From the repository's folder, `opencode run --model <provider>/<model> --title "<ticket ID> · <ticket title>" "<brief>"`, or ask the user to start a session there with the brief. ⚠️

## Name this thread after the ticket

- A session started with `opencode run --title` has its name. For this one, ask the user to rename it, when they want it named. ⚠️

## Open a pull request

- `gh pr create --draft`.

## Wait for CI

- `gh pr checks <number> --watch`.

## Watch a pull request

- OpenCode has no tool that wakes on a new review. End the turn, and tell the user to ask for `@babysit` with the number again after reviews arrive. ⚠️

## Run the app for the user to try

- Start it on this machine, and give the user its local URL.

## Show the user a page

- Open the file in the user's browser, such as with `open <file>` on macOS or `xdg-open <file>` on Linux.

## Sign in to a page

- OpenCode has no saved sign-in or secret prompt for pages. `opencode auth` covers its providers only. ⚠️

## Check that instruction files load

- The global file is `~/.config/opencode/AGENTS.md`, and without one OpenCode reads `~/.claude/CLAUDE.md`. A project's file is `AGENTS.md`, and a folder with no `AGENTS.md` falls back to its `CLAUDE.md`.
- Files named under `"instructions"` in the config also load. The plugin's session note arrives that way, so a prompt that shows the meaning of `[[skill:<name>]]` shows it did.
- `opencode run "<prompt>"` sends the prompt in one non-interactive run.
- To see exactly what the model gets, point a provider's `baseURL` at a local server that prints each request. A file that loaded appears in the system message after a line `Instructions from: <path>`.
