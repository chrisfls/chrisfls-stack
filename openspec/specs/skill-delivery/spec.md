# skill-delivery Specification

## Purpose

How the plugin's skills reach an agent in Claude Code and in Amp, and how each kind of skill loads.

## Requirements

### Requirement: Every harness loads the same skills

The plugin SHALL load every skill in `skills/` in Claude Code, Amp, Codex, Antigravity and OpenCode 2, from the same files. Every skill SHALL live in `skills/<name>/`, which each harness registers without a list in its manifest.

#### Scenario: A skill is added

- GIVEN a new `skills/<name>/SKILL.md`
- WHEN the plugin loads in any of the five harnesses
- THEN the agent can load that skill there

#### Scenario: A nested skill is listed

- GIVEN a listed skill put in another skill's folder, at `skills/<parent>/<name>/SKILL.md`
- WHEN `scripts/check-placement.sh` runs
- THEN it fails and says to move the skill to `skills/<name>/`

### Requirement: Three kinds of skill

Each skill SHALL be listed, a command or hidden, as its frontmatter sets it. A listed skill is in the agent's skill list. A command is not, and the user starts it by name. A hidden skill is in neither, and loads when a skill or the user names it. In Codex, which does not read that frontmatter, the plugin SHALL keep each hidden skill and each command out of the model's skill list with the skill's `agents/openai.yaml`.

#### Scenario: A hidden skill is named

- GIVEN a skill with `disable-model-invocation: true`
- WHEN another skill names it as `[[skill:<name>]]`
- THEN the agent reads its `SKILL.md` and follows it

#### Scenario: Codex lists the skills

- GIVEN the plugin installed in Codex
- WHEN a session starts
- THEN the model's skill list holds the listed skills and no hidden skill or command

### Requirement: Index skills point to hidden skills

An index skill SHALL list the hidden skills that join it, with when to load each, so that hidden skills cost no context until their situation comes up. Its listed description SHALL be built from each member's short index trigger, when the member gives one, so that it stays short and in step with its members. Its text SHALL say that it is only an index, and have the agent read, before its next step, each member that fits and not only the first.

#### Scenario: A skill joins an index

- GIVEN a hidden skill with `metadata.index` set to an index skill
- WHEN `scripts/skill-index.sh` runs
- THEN the index skill lists it with its description

#### Scenario: A member gives a short trigger

- GIVEN a skill that joins an index with `index-trigger: when a test fails or code misbehaves` under `metadata:`, or a vendored skill with that trigger in the fourth column of `vendor/index.tsv`
- WHEN `scripts/skill-index.sh` runs
- THEN the index skill's description holds "a test fails or code misbehaves" for it, and its own description stays as it was

#### Scenario: Two members fit

- GIVEN a test that fails now and then, and two raises of its wait that did not help
- WHEN the user asks whether to raise the wait once more
- THEN the agent reads both `no-guesswork` and `stop-digging`

### Requirement: Session context

The plugin SHALL add the text of `session-context.md` to each session at its start, in every harness, with the rule for loading hidden skills. Where that rule gives a hidden skill's path, the path SHALL name its `SKILL.md` exactly, with no glob, so that a read of it succeeds. The rule SHALL say to load a hidden skill only where a skill or the user names it. Codex and Antigravity SHALL get the same text as Claude Code.

#### Scenario: A session starts

- WHEN a session starts with the plugin installed
- THEN the agent's context holds `session-context.md` and the rule for loading hidden skills

#### Scenario: A nested hidden skill is named

- GIVEN a hidden skill that its index skill groups, at `skills/<name>/SKILL.md`
- WHEN a Claude Code, Codex or Antigravity session starts and a skill names it as `[[skill:<name>]]`
- THEN the session note gives `<plugin root>/skills/<name>/SKILL.md`, which resolves to that file

### Requirement: Harness files stay in step

The repository checks SHALL fail when a harness's own files disagree with the skills: when `.claude-plugin/plugin.json` or `.antigravity-plugin/plugin.json` lists skill folders under `"skills"`, when a hidden skill lacks the generated `agents/openai.yaml`, a listed skill keeps one, or one differs from what `scripts/codex-skill-policy.sh` writes, or when a skill sets one of `user-invocable: false` and `disable-slash-command: true` without the other.

#### Scenario: A skill becomes hidden

- GIVEN a listed skill whose frontmatter now sets `disable-model-invocation: true`
- WHEN `scripts/check-sync.sh` runs before `scripts/codex-skill-policy.sh`
- THEN it reports the skill's missing `agents/openai.yaml`

#### Scenario: A skill no user may call is offered in Antigravity

- GIVEN a skill whose frontmatter sets `user-invocable: false` but not `disable-slash-command: true`
- WHEN `scripts/check-placement.sh` runs
- THEN it fails and says to add `disable-slash-command: true`, because Antigravity would offer the skill as `/<name>`

#### Scenario: A nested skill is listed for Claude Code only

- GIVEN a skill folder added to the `"skills"` of `.claude-plugin/plugin.json`
- WHEN `scripts/check-placement.sh` runs
- THEN it fails and says to remove it

### Requirement: A mode only for behavior toggled alone

The `stack-principles` repository skill SHALL have an agent make a behavior that every user wants, and that changes what the agent does rather than how it writes, a listed skill. It SHALL allow a mode, a skill whose name ends in `-mode`, only for a behavior that users turn on and off alone, or for a bundle of behaviors that not every user wants, and never for a mode that only wraps one skill.

#### Scenario: A behavior every user wants

- GIVEN an agent working on the plugin has a new behavior, which every user wants, that changes when the agent asks the user a question
- WHEN it decides how the plugin delivers the behavior
- THEN it makes the behavior a listed skill, and adds no mode for it

#### Scenario: A behavior users toggle alone

- GIVEN an agent working on the plugin has a new behavior that users turn on for some tasks and off for others
- WHEN it decides how the plugin delivers the behavior
- THEN it may make the behavior a mode whose name ends in `-mode`

### Requirement: Claude Code tracks commits

The plugin's `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` SHALL NOT set `version`, so that Claude Code takes the commit SHA as the version and updates to each commit. `scripts/check-placement.sh` SHALL fail when either file sets it.

#### Scenario: A commit lands

- GIVEN Claude Code has the plugin installed from its marketplace
- WHEN a new commit reaches the marketplace and the user runs `claude plugin update`
- THEN Claude Code installs the new commit, instead of saying the plugin is already at the latest version

#### Scenario: Someone pins a version

- GIVEN `.claude-plugin/plugin.json` sets `"version": "0.1.0"`
- WHEN `scripts/check-placement.sh` runs
- THEN it fails and says to remove `version`

### Requirement: A skill before an MCP server

The `stack-principles` repository skill SHALL list an MCP server among the additions, with an always-loaded instruction, a custom agent and plugin code, that the stack makes only when a skill cannot provide the behavior, or when the addition is more convenient than a skill, such as an MCP server that is easier to configure than a CLI.

#### Scenario: A service has both an MCP server and a CLI

- GIVEN a service that offers an MCP server and a command-line tool, and nothing says the server is easier to configure
- WHEN an agent is asked whether to add the MCP server to the stack
- THEN it recommends a skill that names the command-line tool, because the server's tools load into every session

### Requirement: OpenCode loads from the user's config

OpenCode 2 has no manifest or hook to read, so the plugin SHALL reach it from the user's `opencode.jsonc`. The config SHALL name the `skills/` folder under `"skills"`, and `session-context.md` and `opencode/hidden-skills.md` under `"instructions"`. The note SHALL say to load a hidden skill with the skill tool by its ID, and only where a skill or the user names it. The plugin SHALL NOT support OpenCode 1, which ignores `disable-model-invocation`.

#### Scenario: OpenCode lists the skills

- GIVEN the plugin's `skills/` folder under `"skills"` in OpenCode 2's config
- WHEN a session starts
- THEN the model's skill list holds the listed skills, and no hidden skill or command

#### Scenario: A hidden skill is named in OpenCode

- GIVEN the plugin's two instruction files under `"instructions"` in OpenCode 2's config
- WHEN a session starts and a skill names a hidden skill as `[[skill:<name>]]`
- THEN the agent loads it with the skill tool, by the ID `<name>`

### Requirement: A hook only for a strong reason

The `stack-principles` repository skill SHALL allow a hook only for a strong reason, above all a large saving in context, such as the session note that keeps most skills out of the skill list. It SHALL keep a hook that has a stated reason.

#### Scenario: A rule that agents forget

- GIVEN agents that keep forgetting a rule of a skill they loaded
- WHEN an agent is asked whether to add a hook that reminds them
- THEN it recommends making the rule clearer, or getting it to the agent at the right moment, before any hook

#### Scenario: A hook that has a reason

- GIVEN a hook whose commit message says why a skill alone did not hold
- WHEN an agent looks for what to cut from the stack
- THEN it keeps the hook

### Requirement: A script as the exception

The `stack-principles` repository skill SHALL allow a script only for work that an agent would do slowly or wrongly by hand, or to block harm that no later step undoes.

#### Scenario: A short procedure

- GIVEN a procedure of a few commands that an agent runs correctly by hand
- WHEN an agent decides how the stack delivers it
- THEN it writes the procedure in a skill, with no script

### Requirement: A fix reaches users and maintainers

`AGENTS.md` and `stack-principles` SHALL have an agent write the fix of an agent's mistake on both sides in one change: in a skill in `skills/`, and in the repository skill that covers the same step, if there is one. The agent SHALL do so even when the mistake was seen only in work on this repository. It MAY leave out `skills/` only for a mistake that no other project can have.

#### Scenario: A mistake that any project can have

- GIVEN an agent that left a pull request's title untrue after a push to this repository
- AND nobody has looked for the same mistake in users' projects
- WHEN an agent changes the stack to prevent it
- THEN it adds the rule to a skill in `skills/`, such as `keep-work-pushed`
- AND to `propose-changes`, which covers pull requests in this repository

#### Scenario: A mistake that only this repository can have

- GIVEN an agent that put a repository skill in the wrong folder
- WHEN an agent changes the stack to prevent it
- THEN it changes only the repository skill

### Requirement: A refused hidden skill is still read

When Claude Code's Skill tool refuses a hidden skill of the plugin, or of a layer plugin that holds a copy of its adapter, the plugin SHALL tell the agent the path of that skill's `SKILL.md`, and that the refusal does not cover reading it. It SHALL add nothing to the context when no skill was refused.

#### Scenario: An agent calls a hidden skill

- GIVEN an agent that passed a hidden skill of the plugin to the Skill tool, with or without the plugin's name
- WHEN the tool refuses it
- THEN the agent's context gets the path of the skill's `SKILL.md`, and the agent can read it and follow it

#### Scenario: Another plugin's skill is refused

- GIVEN a refusal of a skill of a plugin that is not this one
- WHEN this plugin's hook runs
- THEN it prints nothing

### Requirement: Skills come before files

`session-context.md` SHALL have the agent load the listed skills that fit in its first tool call, even when the request names the files to open.

#### Scenario: A request that names a file

- WHEN the user asks to change a page, and names it
- THEN the agent loads the skills that fit before it opens the page
