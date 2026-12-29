---
name: computer-use
description: Use when a task needs a desktop app, such as a window to read, a button to click or a screenshot of an app, or the browser that the user is signed in to.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: harnesses
---

# Computer use

This is for a desktop app, and for the user's own browser when [[skill:browser-use]] sends you here. For any other page, use [[skill:browser-use]].

- The tool acts on the user's own computer, where they may be working: act on the one window you need, and take the focus only when the tool can't do without it.
- When the tool fails to read every window, the screen is most likely locked, even when the tool still lists the windows and shows its permissions as granted. On a Mac, check with `ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`, which prints a line only then. Tell the user, and ask them once to unlock it, because only they can. Meanwhile do the rest of the work.
- The system asks the user to allow the tool to read and control apps. Only they can grant that, so name the setting and the app that needs it.

## Tools

Find the harness you run in as [[skill:harnesses]] says, then use its tool:

- Orca: `orca computer`, as the `orca-computer-use` guide says.
- In any Claude Code harness, computer use, on when you have `mcp__computer-use__*` or `mcp__remote-devices__computer_*` tools, or only `enable__mcp__remote-devices__computer`. Read Anthropic's `computer-use` skill first, where it is installed. It is not for pages, so for the user's own browser use Claude in Chrome, or ask for another tool.
- Paseo: ⚠️ Unverified: it has no tool for a desktop app.
- Anywhere else: ask the user which tool to use.
