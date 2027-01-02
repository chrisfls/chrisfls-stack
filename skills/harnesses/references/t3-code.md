# Claude Code in T3 Code

T3 Code's desktop app runs Claude Code sessions as threads, each in a project folder or a worktree. Its own tools start with `t3_` or `mcp__t3-code__`.

## T3 Code's threads

Each thread is one chat in the user's sidebar, with its subagents inside it. A thread per branch or pull request of a stack fills the sidebar.

- Keep one thread per ticket, on the repository's own checkout, not on a worktree.
- Work on each branch in a worktree all the same: from this thread with `EnterWorktree`, or through subagents with their own worktrees.
- Start a new top-level thread only for a ticket, as `chrisfls-stack:stay-in-your-lane` says, or when the user asks.
- Move this thread to a worktree only when the user asks.

## Start a subagent with a model and thinking

- The Agent tool's `model` and `effort`.
- `delegate_task`, with the model and its options in its target, for another provider or a separate checkout.

## Start an agent on a branch in a new worktree

- `delegate_task` with `isolation: "worktree"`, briefed to switch to its branch, because its checkout starts at this thread's commit.
- `create_threads` starts threads in this checkout, so use it only when the user asks for new threads.

## Move this thread to a new worktree

- `EnterWorktree`, so that the thread stays on the repository.
- Use `t3_worktree_handoff` only when the user asks to move the thread itself.

### To another project or machine

- First compare the `repositoryIdentity` of both projects, from `t3_project_list` here and with the destination's `environmentId`.
- Same repository: push this checkout's commits, then call `t3_thread_handoff`, which keeps the conversation.
- Different repositories, or the user said that this project does not exist there: never call `t3_thread_handoff`, because it always fails. Start a new thread there with `t3_thread_launch`, as for "Start a thread for a ticket", with the `projectId` and `environmentId` of the destination.
  - The new thread cannot see this conversation. In `message`, give this thread's ID and `environmentId`, and tell it to read all of it with `t3_thread_read` before it answers. A summary alone is not a move.

## Hand work to another thread

- Find the thread with `t3_thread_search`, and send it a self-contained brief with `t3_thread_send`.
- A child of this thread: `t3_thread_send` to its `childThreadId`, or `SendMessage` to the ID of an Agent tool subagent, as in Claude Code.
- `list_thread_pull_requests` and `list_thread_issues` list the pull requests and issues linked to a thread.
- Send with `mode: "queue"` to wait for a running turn, because `mode: "auto"` steers it.

## Archive this thread

- `t3_thread_organize` with `action: "archive"` and no `threadId`, as the last call of the turn.
- ⚠️ Unverified: that an archive, like a settle, waits for the turn to end.

## Clean archived threads

- `<app>` is `t3-code`. The server must run for a deletion.
- T3 Code's own tools neither list nor delete archived threads.

## Lead child threads

- Start a child with `delegate_task`, and follow the `next` it returns. Its completion wakes this thread with its result, so end the turn instead of polling.
- ⚠️ Unverified: that a child's question also wakes this thread, and that a child can message this thread mid-task with `t3_thread_send` when the brief gives this thread's ID.
- Read a running child with `t3_thread_read`. Start a new review or check as a new `delegate_task`, not as a message.
- Stop a child with `task_cancel`.
- A child on this thread's provider and model, with no other settings, can be the Agent tool in the foreground instead. Run every background child through `delegate_task`.

## Gather questions in one thread

- Find: `t3_thread_list` with `allProjects: true` and `titleContains: "Questions"`, and take the one whose title starts with `Questions ·`, or an older one that starts with `❓ Questions`. `t3_thread_update` with `action: "rename"` gives that one its new title. A settled one comes back with the next message. Your own thread's ID is the `currentThreadId` that it returns when you pass no `environmentId`.
- Start: `t3_thread_launch` with `scratch: true`, its title, its model in `modelSelection`, because it otherwise gets yours, and `clientRequestId: "questions-thread"`, so that two agents don't start two. Then `t3_thread_organize` with `action: "pin"`.
  - T3 Code puts the new thread in a group with yours. Take it out with `t3_thread_group`, `action: "ungroup"` and its ID. Then take your own out too, without an ID, unless `t3_thread_list` shows another thread in that group.
  - Then put the new thread in the group of the questions threads of all the user's machines, which fold together in the sidebar: `action: "group"`, its ID, and exactly this `group`, because its `id` makes them one: `{"id": "55b5f823-3503-47a9-83fb-1473c22cac5f", "name": "Questions", "icon": {"kind": "lucide", "name": "circle-question-mark", "color": "indigo"}}`. When `t3_thread_list` shows another name or icon for that `id`, the user changed it, so pass theirs.
  - After the user archived the thread, the launch returns that same thread and starts nothing. Bring it back with `action: "unarchive"`, then send to it.
- Send with `t3_thread_send` and `mode: "auto"`, which reaches a thread while it works. This thread asks in a card. When T3 Code refuses a question or a drop because the thread waits on that card, or answers that it is `queued`, send it again with `mode: "restart"`, after `t3_queue` with `action: "cancel"` took out the one that waits: that closes the card, and the thread opens a new one with every open question. Never `queue`, which waits until the user has answered the card.
  - `steered` doesn't mean read: when the thread was just about to open a card, your message waits unseen behind it. So after `steered`, call `t3_pending_request` with `action: "list"` and the thread's ID until it shows a card, then `read` that one. When your question is not in it, send the whole message again with `mode: "restart"`.
- Answer a question card with `t3_pending_request` and the asker's `threadId`: `list` gives the ID of each card, `read` its questions, and `respond` takes `answers`, an object with each question's `id` and its answer. It refuses a card that was already answered.
- Link the thread by the `link` that each of these tools returns.

## Find earlier sessions on a ticket or branch

- `t3_thread_search`, then `t3_thread_read`.
- A settled thread is done for now: the user settled it, or T3 Code did once its pull request closed or it went quiet. A new message brings it back. The search does not mark settled threads, but `t3_thread_read` and `t3_thread_list` do, with `settled`.
- The search skips archived threads, such as one that [[skill:dispatch-prompt]] archived after its send. `t3_thread_read` still opens one by its ID. To find one, run `<the plugin's folder>/scripts/find-case.sh <word>...`, which reads the transcripts on this machine.

## Start a thread for a ticket

- `t3_thread_launch`, with the name as `title`, the brief as `message`, and the picked model and thinking as `modelSelection`, such as `{"instanceId": "claudeAgent", "model": "<model ID>", "options": [{"id": "effort", "value": "high"}]}`.
  - `orchestrator_capabilities` lists the model IDs and each model's options.
  - Always pass `modelSelection`. Without it, a thread on another machine runs on the default model of its project there. The result names the model it got: check it against your pick.
  - Never pass `delegatedFrom`, not even to say where the work came from. T3 Code then takes the thread for a subagent: it hides it from the sidebar, and settles it as soon as it answers.

## Name this thread after the ticket

- `t3_thread_update`, with the name.

## Open a pull request

- `pull_request_create`, which links the thread to it.

## Wait for CI

- `watch_pull_request`, then end the turn.
- A thread that another thread started does not wait: it ends with the checks' state in its last line, and the thread that started it waits.

## Watch a pull request

- `watch_pull_request`, then end the turn. It wakes this thread on new reviews, comments and check results.
- A thread that another thread started does not watch, as for "Wait for CI".

## Run the app for the user to try

- Start it on this machine, and give the user its local URL.

## Show the user a page

- Check it with `html_preview`, then show it in the thread with `html_render` and the `contentHeight` that the check returned. Both take the file's path.

## Sign in to a page

- A secret prompt: `request_secret` asks the user in a private card. Use `delivery: "file"` for a command, and read the file only inside that command, such as `"$(cat <file>)"`. The default, a one-use `secretRef`, is for a T3 Code tool that takes one.

## Check that instruction files load

- The same files as `claude-code.md`. Run the check in a session that T3 Code started, not in a terminal, because T3 Code may start Claude Code with settings of its own. ⚠️
