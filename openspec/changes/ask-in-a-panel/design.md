# Design

## Adopt a panel, add a thin layer

Five blind designs for the same problem each built a panel, a store and encryption from nothing, in 190 to 1,635 lines. Plannotator Inbox has these. It lacks three things, which `panel.sh` adds: a name per question, so that a reworded one is not asked twice, one summary per thread, and the choice between panels.

## Only through a script

- Agents never call the panel's program or its own tools. The script sets the switches on each call, passes the thread's identity, and keeps the output to a line or two, where the panel's own guide for agents is 100 KB.
- No plugin or MCP server is added to any harness, because not every harness takes one.

## No cost without a panel

The first version had `chrisfls-mode` name the `panel` skill, so every session of that mode read the whole skill to learn that there was no panel. Now `session-context.sh` runs `panel.sh where` in the project's folder, and prints one line that names the skill only when a panel takes the project. No skill that agents load without a panel mentions it. Setting up a panel is the only switch, and `setup-panel.sh remove` turns it off.

## Settings stay with the user

The names, addresses and patterns of a user's panels are arguments of `setup-panel.sh`, kept in `~/.config/chrisfls-stack/panels`. This repository holds none. A user with several computers keeps the commands in their own dotfiles or layer plugin.

## Which panel

`~/.config/chrisfls-stack/panels` has one line per panel: a name, a port, an address or `-`, and, except for the last, a pattern. A project belongs to the first panel whose pattern matches one of its Git remotes. Remotes hold for every worktree of a repository, and folders don't.

## Opening it from another device

The panel answers only to `localhost`, or to a Tailscale name. For any other private network, the web server that macOS brings listens at the address the user names, and passes requests on as `localhost`. It asks for no password, so the network decides who can answer. Over plain HTTP, browsers show no notifications from the panel.

## Amp

- **The reply:** the panel can wake agents of Claude Code, Codex and T3 Code by itself, but not Amp's. The first message of an Amp thread ends with a link to that thread. A job on the Mac reads the panel's list, finds new replies in threads with such a link, and sends each with `amp threads continue <id> -ox`, which reaches a runner, an orb and a terminal alike. It needs no plugin in the thread. When Amp doesn't take a reply, the job tries again each minute for a day, and `setup-panel.sh status` says so.
- **The line in the first message:** it depends on the project, while the rest of the context is the same everywhere and can sit in Amp's user-level `AGENTS.md`. So the adapter asks for it on its own.
- **An orb reaches the Mac** through the relay that the panel's maker runs, because an orb is on no private network of the user, and Amp's own tunnel refuses private addresses. The messages are encrypted from the orb to the Mac. The maker's relay is the default because it needs no server. Its address is an argument, because the server's code is not open source and the user may want their own.
- **The key** is one JSON line that goes from `setup-panel.sh` into a command the user names, such as `amp secrets set`, and never to the screen. It opens the whole panel, so work and personal matters need a panel each. It carries the panel's pattern, so an orb for another project never uses it.
- **Off by default:** without a key, the panel starts with its relay switched off. Ending the key also deletes the panel's mailbox at the relay from its data.

## Where a question goes

| | |
| --- | --- |
| Nothing else can go on without the answer | The harness's own question tool, always first. Only without one, the panel, never the chat |
| Other work can go on | The panel, and the work goes on |
| The other work ends, and the question is still open | It stays in the panel. Asking again would be the repeat this change is meant to end |
| It approves a step that can't be undone, or that other people see | The harness's own tool, or else the end of the reply, under `### ⚠️ Your approval: <the step>`. Never the panel |

## Summary

The first result after the user writes starts a new part, under the user's request in a few words. The agent says when that is, because a hook on the user's message also fires when a subagent reports.

## The net and `keep-going`

[#139](https://github.com/chrisfls/chrisfls-stack/pull/139) adds another Stop hook, which sends the agent back to take a step instead of asking. Hooks of one event run at the same time, so both could answer one message. Whichever change merges second makes one hook command of the two: `keep-going` first, and the panel only when it lets the turn end.

## The net leaves approvals alone

In the first test runs, agents rightly kept an approval in the reply, were sent back by the hook, and then ended with "the question is in my previous reply", which the user does not read. So an approval has a heading of its own, and the hook skips a message that holds one.

## Provisional names

- `ask-in-a-panel`: this change folder and its branch.
- `panel`: the skill, `panel.sh` and `setup-panel.sh`.
- `question-to-panel.sh`: the Stop hook's script.
- `CHRISFLS_STACK_PANEL`: the secret that gives a cloud machine its panel.
- `cloud` and `watch`: the commands of `setup-panel.sh` and `panel.sh` for cloud machines and for replies to Amp.
