---
name: stack-principles
description: Use when deciding what to add to, change in or remove from the agent stack, or where a change belongs, such as a rule, skill, script, hook or line of AGENTS.md.
---

# Stack principles

## Pareto

- Choose the simplest change that delivers most of the value. Stop when more work adds complexity faster than results.
- Weigh an addition by what it costs every agent that loads it, not only by the failure it fixes. A mistake that is rare and cheap to correct gets no rule.
- Sharpen or cut a line before you add one. In a skill that only grows, the lines that matter get lost.
- Do not count on clever wording. The right knowledge at the right moment helps an agent, with nothing beside it to distract.

## Skills first

- A skill is the default unit for knowledge, workflows, principles and conventions.
- When agents break a rule, assume it is unclear, buried or read too late, and fix that.
- Be careful with hooks. Add one only for a strong reason, above all a large saving in context, such as the session note that keeps most skills out of the skill list. A hook with a stated reason stays.
- Avoid scripts. Write one only for work an agent would do slowly or wrongly by hand, such as measuring every skill, or to block harm that no later step undoes.
- Add an always-loaded instruction, a custom agent, an MCP server or plugin code only when a skill cannot provide the behavior, or when it is more convenient than a skill, such as an MCP server that is easier to configure than a CLI. Say why in the commit message.
  - An MCP server loads its tools into every session, used or not, while a skill costs context only in the sessions that load it.
- Make a behavior every user wants a listed skill when it changes what the agent does, not how it writes. Put one tied to a rarer situation in an index.
- Make a mode, a `-mode` toggle, only for a behavior users toggle alone, such as `hurry-mode`, or to bundle behaviors not every user wants. Never one that wraps one skill.
- Keep the session context to a few lines for behavior that must hold from the first turn, such as which skill to load first.

## Single source of truth

- Keep each fact and each concern in one place, because a copy drifts unnoticed. Everything else names the skill or file that holds it, such as a project's own document on its branch names.

## Which plugin

- Put a change generic to any project or person in this plugin. Put one specific to an employer, client, product or person in a layer plugin that builds on it, as `AGENTS.md` says.
- A layer plugin changes a skill of this plugin only through an override, as the `override-skills` repository skill says.

## What stays in AGENTS.md

`AGENTS.md` loads in every session, and repositories that vendor this one import it. Move a rule to a repository skill unless one of these holds:

- It guards against harm that no later step undoes, such as a leaked secret.
- The agent would break it before it knew to load a skill, such as the branch to work on.
- It is a one-line pointer to a repository skill.

Write each line so that it reads correctly from every repository that imports it.
