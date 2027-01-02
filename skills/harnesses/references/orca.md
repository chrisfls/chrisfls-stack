# Claude Code in Orca

Orca is a desktop app that runs terminal agents, such as Claude Code, in parallel worktrees, each a workspace in its sidebar.

- Agents drive Orca with its command-line tool. Run the one that `ORCA_CLI_COMMAND` names when it is set, and `orca` otherwise. Below, `orca` stands for it.
- Before the first Orca command, load the guide that matches the installed version: `orca skills get orca-cli`. Load `orca skills get orchestration` for agents that report back, and `orca skills get orca-computer-use` for a desktop app.
- `ORCA_TERMINAL_HANDLE` is this agent's own handle, for other agents to message.

## Start a subagent with a model and thinking

- The Agent tool's `model` and `effort`.
- For another agent, such as Codex, that reports back: an Orca worker, as the `orchestration` guide says, with `--model` and `--effort`. Then end the turn, and Orca wakes this agent with the result.

## Start an agent on a branch in a new worktree

- The Agent tool with `isolation: "worktree"`, briefed to switch to its branch.
- To hand a branch off in its own Orca workspace, with nothing expected back: `orca worktree create --name <name> --parent-worktree active --agent claude --model <id> --effort <level> --prompt "<brief>" --json`.

## Move this thread to a new worktree

- `EnterWorktree`.

## Hand work to another thread

- Find the agent with `orca agent list --json`.
- Send a chat agent a self-contained brief with `orca agent send <id> "<brief>" --json`. Send a terminal agent one with `orca orchestration send --to <handle> --subject "<topic>" --body "<brief>" --json`.
- A subagent this agent started with the Agent tool: `SendMessage` to its ID, as in Claude Code.

## Archive this thread

- ⚠️ Unverified: an Orca command that archives an agent. End the turn instead.

## Clean archived threads

- `<app>` is `orca`. Orca cannot archive a workspace yet (1.4.323), so every command needs `--all`, such as `orca list --all --sort age`. A deletion removes the workspace's worktree and keeps its branch. Orca refuses one with uncommitted changes, so never add `--force` for it. For the sessions of its agents, use the entry of the agent that ran there, such as `claude-code.md`.

## Lead child threads

- Start a child that reports back as an Orca worker, as the `orchestration` guide says, and give it this agent's `ORCA_TERMINAL_HANDLE`. Then end the turn: Orca wakes this agent with the result.
- Or start one with the Agent tool in the background, as in Claude Code.
- Message a child as "Hand work to another thread" says.

## Gather questions in one thread

- Find: `orca agent list --json`, which lists this machine's agents, and take the one whose workspace has a name that starts with `Questions ·`, or an older one that starts with `❓ Questions`.
- Start: Orca's sidebar groups by project, and a project can be a plain folder. So the group is a folder named `Questions`, at `~/.local/share/Questions` on each machine: create it, then `orca repo add --path <its absolute path> --kind folder --json`.
  - Then `orca agent launch --agent claude --worktree path:<its absolute path> --model <id> --effort <level> --prompt "<first message>" --json`, and `orca worktree set --worktree path:<its absolute path> --display-name "<title>" --json`, which also gives an older one its new title.
  - ⚠️ Unverified: that a folder takes a display name, and that Orca shows the folders of several machines as one project.
- Send as for "Hand work to another thread", and give your `ORCA_TERMINAL_HANDLE` as your thread's ID. A busy chat agent queues the message.
- Nothing answers a question card from another workspace, so ask a question that stops all work only in the chat.

## Find earlier sessions on a ticket or branch

- `orca search "<ticket or branch>" --json`, after `orca search --index-status --json` shows that the user turned search on. Each hit names its session and a `resumeCommand`.
- Search the session transcripts under `~/.claude/projects/` for it.

## Start a thread for a ticket

- `orca worktree create --name <name> --no-parent --agent claude --model <id> --effort <level> --prompt "<brief>" --json`, then `orca worktree set --worktree id:<id> --display-name "<name>" --json`, with the `id` it printed.

## Name this thread after the ticket

- `orca worktree set --worktree active --display-name "<name>" --json`.

## Open a pull request

- `gh pr create --draft`.

## Wait for CI

- `gh pr checks <number> --watch`.

## Watch a pull request

- Claude Code has no tool that wakes on a new review. End the turn, and tell the user to start the rounds with `/loop 10m /chrisfls-stack:babysit <number>`.

## Run the app for the user to try

- Start it on this machine, and give the user its local URL. `orca ports --json` gives a dev server's port and the URL it printed.

## Show the user a page

- Open the file in the user's browser, such as with `open <file>` on macOS or `xdg-open <file>` on Linux.

## Sign in to a page

- A saved sign-in: Orca's browser keeps its profiles. `orca tab profile list` lists them, and `orca repo set --browser-profile <id>` opens the repository's new tabs on one.
- Fill a secret only from standard input: `<secret reader> | orca fill --page <id> --element <ref> --value-stdin --json`, never with `--value`.
- ⚠️ Unverified: Orca has no secret prompt of its own. When the user signs in themselves, they do it in Orca's browser.

## Check that instruction files load

- The same files as `claude-code.md`. Run the check in a session that Orca started, not in a terminal, because Orca may start Claude Code with settings of its own. ⚠️
