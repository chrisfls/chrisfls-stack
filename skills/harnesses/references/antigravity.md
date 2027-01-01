# Antigravity

Google Antigravity, with the plugin installed from `.antigravity-plugin/plugin.json`. Skills are commands named `/<name>`, without the plugin.

## Start a subagent with a model and thinking

- `invoke_subagent`, with a subagent that `define_subagent` made for the model, or the built-in research one. ⚠️ Whether a subagent takes a thinking setting is untested. The model IDs that `agy models` lists end in their thinking level, such as `gemini-4-hydrogen-high`, with `xhigh` for extra high.

## Start an agent on a branch in a new worktree

- Make the worktree with `git worktree add`, then `invoke_subagent`, briefed to work only in that folder. ⚠️

## Move this thread to a new worktree

- Antigravity has no tool for it. Make the worktree with `git worktree add`, and ask the user to open that folder in a new conversation with the brief. ⚠️

## Hand work to another thread

- `send_message` to the other agent, with a self-contained brief. ⚠️

## Archive this thread

- ⚠️ Unverified: a way to archive a conversation. End the turn instead.

## Clean archived threads

- `<app>` is `antigravity`, for the conversations of `agy`, the app and the IDE. It also takes `--all`. A deletion takes a conversation's subagents, and leaves the files it made, in its `brain` folder. ⚠️ That `agy`'s own Agent View marks an archived conversation as the app does is not tested.

## Lead child threads

- Start each child with `invoke_subagent`, or ask the user to start a swarm with `/swarm`, and brief each child to end its run with its question or blocker. ⚠️

## Gather questions in one thread

- Inside T3 Code or Paseo, whose `mcp__t3-code__*` or `mcp__paseo__*` tools you then have: as the same entry of `t3-code.md` or `paseo.md` says.
- Otherwise, the questions file, because no thread here takes the user's answers for another one.

## Find earlier sessions on a ticket or branch

- Ask the user which earlier conversation covers it. ⚠️

## Start a thread for a ticket

- Ask the user to start a conversation for it, with the name, the brief and the picked model, whose ID ends in its thinking.

## Name this thread after the ticket

- Ask the user to name the conversation, when they want it named. ⚠️

## Open a pull request

- `gh pr create --draft`.

## Wait for CI

- `gh pr checks <number> --watch`.

## Watch a pull request

- Antigravity has no tool that wakes on a new review. End the turn, and tell the user to run `/babysit <number>` again after reviews arrive. ⚠️

## Run the app for the user to try

- Start it on this machine, and give the user its local URL. The browser subagent can open it to check the page first. ⚠️

## Show the user a page

- Open the file in the user's browser, such as with `open <file>` on macOS or `xdg-open <file>` on Linux. ⚠️

## Sign in to a page

- A saved sign-in: the browser subagent's own browser profile, where the user signed in before. ⚠️
- Antigravity has no secret prompt.

## Check that instruction files load

- A project's file is `AGENTS.md`. Antigravity reads that file in the folders above the project's too, so a canary in a parent folder also shows. ⚠️ It also reads `GEMINI.md` and `.agents/rules/*.md`, which no test confirmed.
- The global file is `~/.gemini/GEMINI.md`.
- ⚠️ Antigravity's release notes say it cuts the end off a rule file past a size limit. The canary line goes last, so that a cut shows.
- `agy -p "<prompt>"` sends the prompt in one non-interactive run.
