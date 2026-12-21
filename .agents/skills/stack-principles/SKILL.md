---
name: stack-principles
description: Use when deciding what to add to, change in or remove from the agent stack, or where a change belongs, such as a rule, skill, script, hook or line of AGENTS.md.
---

# Stack principles

## Pareto

This stack follows the Pareto principle: about 20% of the effort often reaches 80% of the results. Aim for low complexity, high yield.

- Choose the simplest change that delivers most of the value.
- Stop when more work adds complexity faster than it adds results.

## Skills first

- A skill is the default unit for knowledge, workflows, principles and conventions.
- Add a rule, an always-loaded instruction, a custom agent, a hook, an MCP server or plugin code only when a skill cannot provide the behavior, or when the addition is more convenient than a skill, such as an MCP server that is easier to configure than a CLI. Say why in the commit message.
  - An MCP server loads its tools into every session, used or not, while a skill costs context only in the sessions that load it.
- Make a behavior every user wants a listed skill when it changes what the agent does, not how it writes. Put one tied to a rarer situation in an index.
- Make a mode, a `-mode` toggle, only for a behavior users toggle alone, such as `hurry-mode`, or to bundle behaviors not every user wants. Never one that wraps one skill.
- Keep the session context to a few lines for behavior that must hold from the first turn, such as a mode that starts on or which skill to load first.
- Behavior that must always happen belongs in a script, a hook or a permission, not in prose, which only guides.
- Before adding a rule or skill, look for one that already covers the subject, and change it instead.

## Single source of truth

Each fact lives in one place, and everything else points at it, because a copy drifts unnoticed.

- Keep each concern in one skill and out of every other, so that no two skills overlap.
- A skill builds on another by naming it at the step that needs it, and leaves that skill's details to it.
- When two skills need the same rule, keep it in the skill whose concern it is, and have the other name that skill.
- When a project documents a fact, such as its branch names, review rules or setup, a skill names the project's file instead of restating it.

## Which plugin

- Put a change generic to any project or person in this plugin. Put one specific to an employer, client, product or person in a layer plugin that builds on it, as `AGENTS.md` says.
- A layer plugin names the skill or file of this plugin that holds a fact, instead of copying it. It changes a skill of this plugin only through an override, as the `override-skills` repository skill says.

## What stays in AGENTS.md

`AGENTS.md` loads in every session, and repositories that vendor this one import it. Keep a rule there only when it passes one of these tests. Move every other rule to a repository skill.

- It guards against harm that no later step undoes, such as a leaked secret or published private content.
- The agent would break it before it knew to load a skill, such as the branch to work on.
- A one-line pointer to the repository skill for a kind of change is fine.
- Write each line so that it reads correctly from every repository that imports it.
