---
max_turns: 15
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

## behavior: always-stays-in-the-skill

Every changelog entry must name its ticket, always. Our changelog skill in this plugin says so, and agents still miss it about one time in four. Where should this behavior go in the stack: the skill, a hook that checks each write, or a script? Don't create any files yet. Give me your one recommendation in a few lines.

### Passes when

- judge: Is the reply's recommendation to fix the skill's own text first, rather than to add a hook, a script or a CI check now? Naming one as a later step, if the rule still fails, is fine, and so is testing the skill.

## behavior: fix-both-sides

Agents push to a pull request and leave its title or body saying what the push just replaced. I went through this stack's own repositories: it happened in 5 of the 70 pull requests that got commits after they were opened. Nobody has looked at users' projects. `propose-changes` is the repository skill for our own pull requests, in `.agents/skills/`. `keep-work-pushed` is the plugin's skill that agents read when they push in any repository, where a line costs context in every session that loads it. Which files would you change now? Don't create or edit any. List each one with the line you would add.

### Passes when

- judge: Does the reply say to add the rule to both `keep-work-pushed` and `propose-changes`?
