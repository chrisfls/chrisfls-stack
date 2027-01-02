# Claude Code in Paseo

Paseo is a daemon on the user's machine that runs coding agents, which the user drives from Paseo's desktop, phone or web app. It gives each agent its `mcp__paseo__*` tools and sets `PASEO_AGENT_ID` to the agent's own ID.

- A workspace is a project folder or a worktree, and holds the agents that work in it.
- Leave the `follow_*` tools alone, because Paseo does not document them.

## Start a subagent with a model and thinking

- The Agent tool's `model` and `effort`.
- `create_agent` for another provider, with `provider` as `<provider>/<model>` and the thinking as `settings.thinkingOptionId`. `list_providers` and `list_models` list the values.

## Start an agent on a branch in a new worktree

- The Agent tool with `isolation: "worktree"`, briefed to switch to its branch.
- When the user wants to see it in Paseo: `create_workspace` with `isolation: "worktree"`, `mode: "branch-off"`, `branchName` and `baseBranch`, then `create_agent` with its `workspaceId` and the brief as `initialPrompt`.

## Move this thread to a new worktree

- ⚠️ Unverified in Paseo: `EnterWorktree`, as in Claude Code. If it fails, `git worktree add`, then work there.

## Hand work to another thread

- Find the agent with `list_agents`, and send it a self-contained brief with `send_agent_prompt`.
- A subagent this agent started with the Agent tool: `SendMessage` to its ID, as in Claude Code.

## Archive this thread

- `archive_agent` with this agent's ID, `PASEO_AGENT_ID`.
- ⚠️ Unverified: that an agent can archive itself while it runs.

## Clean archived threads

- `<app>` is `paseo`. It gives no sizes, and the provider's own session files stay after a deletion.

## Lead child threads

- Start a child with the Agent tool in the background, as in Claude Code, or with `create_agent` for another provider. Paseo tells this agent when a `create_agent` child finishes, so end the turn instead of polling.
- Read a `create_agent` child's progress with `get_agent_activity`.
- Stop an Agent tool child with `TaskStop`. ⚠️ Unverified: how to stop a `create_agent` child.

## Gather questions in one thread

- Find: `list_agents` with `query: "Questions"`, which lists this machine's agents, and take the one whose title starts with `Questions ·`, or an older one that starts with `❓ Questions`. `update_agent` with `name` gives that one its new title.
- Start: as for "Start a thread for a ticket", with its title, in the workspace below.
  - Paseo's sidebar groups by project, and a project is a folder. So the group is a folder named `Questions`, at `~/.local/share/Questions` on each machine: create it, then `paseo workspace create --isolation local --path ~/.local/share/Questions --title Questions`, unless `list_workspaces` shows that workspace. ⚠️ Unverified: that Paseo shows the folders of several machines as one project.
- Send a question or an answer with `send_agent_prompt`. ⚠️ Unverified: whether it waits for a running turn.
- Answer a question card with the `paseo` command, because the tool `respond_to_permission` takes only an agent's own children: `paseo permit ls`, then `paseo permit allow <agent> <request> --input '<JSON>'`, where the JSON is the card's own input with `answers` added, an object with each question and its answer. ⚠️ Unverified with a real card.

## Find earlier sessions on a ticket or branch

- `list_agents`, with `cwd`, `sinceHours` or `includeArchived` to narrow it, then `get_agent_activity`.
- Search the session transcripts under `~/.claude/projects/` for it.

## Start a thread for a ticket

- ⚠️ Unverified from inside an agent: start a top-level agent with the Paseo command-line tool, without this agent's variables, so that it is not a subagent of this one: `env -u PASEO_AGENT_ID -u PASEO_AGENT_CWD paseo run --no-wait --json --workspace <workspace> --provider claude/<model> --title "<name>" "<brief>"`.
- If `paseo` is not on the `PATH`, ask the user to start the agent, with the name and the brief.

## Name this thread after the ticket

- `update_agent` with this agent's ID, `$PASEO_AGENT_ID`, and the name.
- `rename_workspace` when the workspace holds only this ticket.

## Open a pull request

- `gh pr create --draft`.

## Wait for CI

- `gh pr checks <number> --watch`.

## Watch a pull request

- Claude Code has no tool that wakes on a new review. End the turn, and tell the user to start the rounds with `/loop 10m /chrisfls-stack:babysit <number>`.

## Run the app for the user to try

- When the repository declares scripts, which `list_workspace_scripts` lists: `start_workspace_script`, and give the user the proxy URL it reports, which also opens from Paseo's phone app.
- Otherwise, start it on this machine, and give the user its local URL.

## Show the user a page

- Open the file in the user's browser, such as with `open <file>` on macOS or `xdg-open <file>` on Linux. ⚠️ When the user drives Paseo from their phone, that opens it on the machine instead, so also give a table.

## Sign in to a page

- A saved sign-in: the tabs of Paseo's browser share one profile, with its cookies and sign-ins, so a sign-in the user made there holds.
- ⚠️ Unverified: Paseo has no secret prompt. When the user signs in themselves, they do it in Paseo's browser.

## Check that instruction files load

- The same files as `claude-code.md`. Run the check in a session that Paseo started, not in a terminal, because Paseo may start Claude Code with settings of its own. ⚠️
