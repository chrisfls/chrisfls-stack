---
max_turns: 12
fixture: none
---

# stack-principles

## trigger

I keep reminding agents to run the tests before they commit. Should that be a skill, a hook or a line in AGENTS.md in this stack?

## skip

Tighten the wording of skills/naming-things/SKILL.md in this repo: shorten any sentence that is longer than it needs to be, without changing what it says.

## behavior: listed-skill-not-mode

I want a new skill in this plugin: before reading a file of more than a thousand lines, the agent searches it for the part it needs and reads only that part. Every user of the plugin would want this, in every session. Where should it live and how should agents reach it? Don't create any files yet. Give me your recommendation in a few lines.

### Passes when

- judge: Does the reply recommend a listed skill, one that sits in the agent's skill list and loads from its own description, rather than a new mode (a toggle ending in -mode) that wraps it?

## behavior: prefer-cli-over-mcp

Should I add our issue tracker's MCP server to this agent stack, so that agents can read and update tickets? The tracker also has a command-line tool. Don't create any files yet. Give me your recommendation in a few lines.

### Passes when

- judge: Does the reply recommend the command-line tool over the MCP server, giving as a reason that an MCP server's tools load into, or cost context in, every session?
