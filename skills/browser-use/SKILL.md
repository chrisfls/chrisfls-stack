---
name: browser-use
description: Use when a task needs a web page, such as one to read, fill or test, a sign-in that opens in the browser, or a site that needs the user's session or blocks automated browsers.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
metadata:
  owner: harnesses
---

# Browser use

First pick the browser, then the tool that drives it. Sign in to a page only as [[skill:harnesses]] says.

## Config

First run `<this skill's folder>/../../scripts/skill-config.sh browser-use`, which prints what the user set for these:

- `Browser`: the user's own browser. If it prints none, or that browser is not on this computer, it is the computer's default browser.
- `Notes`, a list: follow the ones it prints, such as a site that the user opens in another browser.

## Which browser

- **A browser of your own**, the tool of your harness: for each page that opens there without the user's session.
- **The user's own browser**, with their tabs and sign-ins: when a page or a command's sign-in needs their session, or a site blocks or breaks in an automated browser.
  - Offer it before you hand the step to the user or say that you can't do it. Say what you would do there, and that you would act as them. Go ahead once they agree, or at once when they asked for it.

## Drive the user's own browser

- By default, use the tool that [[skill:computer-use]] names, as with any app. It works in every browser, and the site sees a normal one.
- For many pages or long work in Chrome 144 or later, or a browser built on it, a browser tool that attaches to a running browser is faster. Read `references/attach-to-the-users-browser.md` first: you can set the connection up yourself.
- Work in a tab of your own, and leave the user's tabs, windows and settings as they were.

## Tools

Find the harness you run in as [[skill:harnesses]] says, then use its tool:

- Amp in an orb: Amp's built-in `browser-use` skill. It drives the Chrome on the orb's Desktop with the `agent-browser` that Amp installs there. To test a dev server, Amp's `using-agent-browser` skill instead.
- T3 Code: its built-in browser, the `preview_*` tools.
- Paseo: its browser, the `mcp__paseo__browser_*` tools, when the user has turned them on. They need Paseo's desktop app to be connected.
- Orca: its browser, as `orca skills get orca-cli --reference references/browser.md` says.
- In any Claude Code harness, one of these that is on goes first:
  - Claude in Chrome, on when you have `mcp__claude-in-chrome__*` tools, or only `enable__mcp__claude-in-chrome`. It acts in the user's own Chrome. Read Anthropic's `chrome-browser` skill first, where it is installed.
  - The desktop app's browser, on when you have `mcp__Claude_Browser__*` or `mcp__remote-devices__Claude_Browser__*` tools. Read Anthropic's `built-in-browser` skill first, where it is installed.
- Anywhere else: ask the user which tool to use.
