---
name: stack-principles
description: Use when deciding what to add to, change in or remove from the agent stack, or where a change belongs, such as a rule, skill, script, hook or line of AGENTS.md.
---

# Stack principles

## Hide until needed

Assume that an agent has ADHD: everything in its sight competes for its attention.

- Put each thing in the last of these places that still reaches the agent in time: the session context, a few lines for what must hold from the first turn; a listed skill; an index skill's line; a hidden skill; a reference file.
- Move a thing nearer only after agents missed it where it was.
- Name the moment to open each hidden thing where the agent already is, or no agent finds it. `scripts/skill-map.py` reports what is lost or hard to find.

## Pareto

- Choose the simplest change that delivers most of the value. Stop when complexity grows faster than results.
- Weigh an addition by what it costs every agent that loads it, not only by the failure it fixes. A mistake that is rare and cheap to correct gets no rule.
- Sharpen or cut a line before you add one. Do not count on clever wording.

## Skills first

- A skill is the default unit for knowledge, workflows, principles and conventions.
- When agents break a rule, assume it is unclear, buried or read too late, and fix that.
- Add a hook only for a strong reason, above all a large saving in context. A hook with a stated reason stays.
- Avoid scripts. Write one only for work an agent would do slowly or wrongly by hand, or to block harm that no later step undoes.
- Add an always-loaded instruction, a custom agent, an MCP server or plugin code only when a skill cannot provide the behavior, or when it is more convenient than a skill. Say why in the commit message.
  - An MCP server loads its tools into every session, used or not.
- Make a behavior every user wants a listed skill when it changes what the agent does, not how it writes. Put one tied to a rarer situation in an index.
- Make a mode, a `-mode` toggle, only for a behavior users toggle alone, such as `hurry-mode`. Never one that wraps one skill.
- Make a behavior not all users want a part of `setup-stack`, in its `references/instructions.md`, with its rules in the skill's `## Essentials`.

## Single source of truth

- Keep each fact and concern in one place, because a copy drifts unnoticed. Everything else names the skill or file that holds it. The one exception is below.

## Both sides

Write the fix of something an agent did wrong in two places, in one change:

- A skill in `skills/`, always, because agents do the same in users' projects. Never wait for a case from there. Leave it out only for a mistake no other project can have.
- The repository skill in `.agents/skills/` that covers the same step, if there is one, because agents here may lack the plugin.

## Which plugin

- Put a change generic to any project or person in this plugin. Put one specific to an employer, client, product or person in a layer plugin that builds on it, as `AGENTS.md` says.
- A layer plugin changes a skill of this plugin only through an override, as `override-skills` says.
- Before changing `AGENTS.md`, read `references/agents-md.md`.
