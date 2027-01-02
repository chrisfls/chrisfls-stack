# Amp

Each Amp thread runs in an orb or on a runner. Where the two differ, the entry says which.

- An orb is a cloud machine that belongs to one thread, with its own clone of the repository, so no other thread changes its files. `AMP_ORB` is set inside one.
- An orb pauses when its thread is idle, and wakes with its files and services when the thread gets a message.
- A runner is an Amp process on the user's machine. Its threads share that machine's checkouts.

## Start a subagent with a model and thinking

- `Task` when this thread's model and thinking fit the job, because it runs on them.
- Otherwise `create_thread`, in the agent mode from `list_agent_modes` that fits, and wait for it with `wait_for_threads`.
- Where Amp's official plugins are installed, use their agents instead of `Task`.
  - `finder` searches the workspace, and `librarian` reads other repositories. Both run on Haiku at the lowest thinking.
  - `oracle` reviews code and advises on hard decisions. It runs on Opus at medium thinking.
- Install Amp's plugins only when the user asks, with `amp plugins add @amp/<name>`, without `--auto-update`, because an update overwrites the edited model. Then set `MODEL` and `REASONING_EFFORT` at the top of each file.
  - `amp plugins show-agent-options --json` lists the values. Extra high thinking is `xhigh`.

## Start an agent on a branch in a new worktree

- In an orb: `create_thread` for a child thread in an orb, which gets its own working copy, briefed to check out its branch from its base. Wait for it with `wait_for_threads`.
- On a runner: `create_thread` with `executor: "runner"`, the `runner_id` and a `worktree` name, so that Amp starts it in a new worktree, briefed to switch to its branch. Wait for it with `wait_for_threads`.

## Move this thread to a new worktree

- In an orb: create the branch in the orb's checkout, because no other thread uses it.
- On a runner: `git worktree add`, then work there.

## Hand work to another thread

- Find the thread as "Find earlier sessions on a ticket or branch" says, and send it a self-contained brief with `send_thread_message`. A paused orb wakes up to run it.
- A `Task` subagent of this thread: continue it with `Task` and its `id`.

## Archive this thread

- `amp threads archive <this thread's ID>`.
- ⚠️ Unverified: that a thread can archive itself while its turn runs, and that the `amp` command is signed in inside an orb.

## Clean archived threads

- `<app>` is `amp`. It covers the user's whole account, from any machine, and frees no space on this one.
- In an orb: stars and the rule would vanish with the orb, so set them on the user's own machine.

## Lead child threads

Inside a Space, keep to the Space's own way of starting and tracking threads.

- Start a child with `create_thread`. Give it this thread's ID in the brief, and ask it to reply with `send_thread_message` when it is done, blocked or has a question. Amp adds an authenticated reply route to each message.
- A reply arrives as a message. Use `wait_for_threads` only when this thread cannot go on without a result, and never on a child you asked to reply.
- A settled thread may be waiting for input instead of done: check it with `read_thread` or `get_thread_status`. `get_thread_status` with `relay_dialogs: true` relays its open question to the user.
- For a short task on this thread's model, `Task` with `mode: "async"`. Its result arrives on its own, but it cannot message this thread before it ends. Stop it with `subagent_stop`.
- ⚠️ Unverified: a tool that stops a child thread. Send it a message to stop instead.

## Gather questions in one thread

- Find: `amp threads search '"Questions" author:me' --json`, and take the one whose title starts with `Questions · <this machine's hostname>`, or an older one that starts with `❓ Questions` and names this machine or none. Amp lists the threads of all the user's machines. In an orb, take one whose machine has its runner in `amp runner list`.
  - `amp threads rename <thread> "<title>"` gives an older one its new title.
- Start: `amp --visibility private --title "<title>" --label questions --executor runner:<id> --runner-dir <folder> -x "<first message>"`, on a runner that `amp runner list` names. Pass the visibility, because a thread is otherwise open to the workspace.
  - The label is the group: Amp lists all threads that have it together. Give it to an older one with `amp threads label <thread> questions`.
  - Never start it with `amp threads new`: such a thread belongs to no runner, so its messages wait until someone opens it.
- Send a question or an answer with `send_thread_message`. A message also answers the question card of `ask_user_choice`, so never look for a card.
- ⚠️ Unverified: that `amp` is signed in inside an orb. With no runner, or when the command fails in an orb, whose files the user does not edit, keep the questions in the reply.

## Find earlier sessions on a ticket or branch

- `amp threads search <ticket or branch>`, then `amp threads markdown <thread>`.
- `pr:<number> repo:github.com/<owner>/<repo>` in the query finds the threads on a pull request.
- Read a thread whose link you have with Amp's Read Thread tool.

## Start a thread for a ticket

- Create a Space for the ticket with `amp spaces create "<name>" --project <project> --goal "<ticket title>"`.
- Start its first thread with the brief by passing `--space <Space>` to `amp` in execute mode, with the picked model and thinking as `--model <provider>/<model> --effort <level>`. The Space's agent starts the ticket's other threads.

## Name this thread after the ticket

- No step, because Amp names its threads itself, and the ticket's Space carries the name.

## Open a pull request

- `gh pr create --draft`.

## Wait for CI

- `gh pr checks <number> --watch`.

## Watch a pull request

- Subscribe this thread, with Amp's GitHub subscription, to the pull request's comments and reviews, and to the checks of its head commit. Events then continue this thread, not a new one.
- Subscribe to the checks again after each push, because a checks subscription follows one commit.
- End the turn. On each event, run the next round: the subscription carries no instructions.
- It needs the Amp GitHub App on the repository. Without it, tell the user to run babysit again when feedback arrives.
- Unverified: whether an event wakes a paused orb, and what happens to events while a runner is offline.

## Run the app for the user to try

- In an orb: a portal, a URL to a web server in the thread's orb, which people with access to the thread can open.
  - Start the servers that the repository declares in `.amp/services.yaml` with `amp orb services ensure`. Otherwise, start one with `amp orb service start app --command '<command>' --portal --title App`.
  - Make the server listen on `$PORT`, and start it only with `amp orb service`, because a server started with `&` or `nohup` gets no portal.
  - Give the user the URL that the command prints, never a localhost URL.
  - The orb pauses when idle, and the server starts again when someone opens the portal.
- On a runner: start it on this machine, and give the user its local URL.

## Show the user a page

- On a runner: open the file in the user's browser, such as with `open <file>` on macOS or `xdg-open <file>` on Linux.
- In an orb: serve the file's folder through a portal, as "Run the app for the user to try" says.

## Sign in to a page

- In an orb, a saved sign-in: an Amp Profile holds sign-ins that Amp saves for the user across orbs. `amp orb desktop ensure` names the thread's profile. Load another one that the user names with `amp profile list`, then `amp profile use "<name>"`.
- In an orb, the orb's Chrome keeps its profile, so a sign-in the user made by hand in the Desktop tab also holds.
- A secret prompt: Amp's secret-reading tool, `read_secret_securely`, when this thread has it, asks the user for a password or code and writes it to a file. Pass the file as `browser-use` says, such as `fill <ref> "$(cat <path>)"`.
- In an orb, hand a CAPTCHA or a passkey prompt to the user in the Desktop tab, as `browser-use` says.

## Check that instruction files load

- The global file is `~/.config/amp/AGENTS.md`. A project's file is `AGENTS.md`.
- On a runner, both files apply.
- ⚠️ In an orb, run the check there too. An orb holds only what Git or Amp's hosted repositories hold, so the global file may not reach it.
