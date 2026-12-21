# Upstream layer skills

## Why

A layer plugin often keeps a whole skill because part of it is its own data, such as a team's repositories, hosts or people. The method in the rest of it would help any user of this plugin, but they never get it. `stack-principles` says a change generic to any project belongs here, but nothing says how to find such skills in a layer plugin, how to split one, or how to keep the general version from revealing the layer plugin.

Every layer plugin needs this procedure from its first skill, so it belongs with what layer plugins get from this plugin, not in any one of them.

A skill that is mostly data, such as a people directory, gains little from a split: the method left is a few lines, and the data differs for each user and goes stale. A generator, a skill here that builds the data from the user's own sources, can fit it better.

## What changes

- A new repository skill, `upstream-layer-skills`, gives the work as deliverables in order:
  - a list of candidate skills, each with a verdict, where the layer plugin's maintainer picks;
  - a list of the source skill's data terms, kept outside this repository and the layer plugin;
  - the general skill, written in new words, with its test;
  - a leak check of the diff, the commit messages, the tests and the pull request before each push;
  - the layer plugin's remainder, as an override of the general skill.
- It says when to split a skill, when to write a generator instead, and when to keep the skill in the layer plugin.
- `AGENTS.md` lists it with the other repository skills.

## Impact

- Capability `layer-plugins`: three added requirements.
- `.agents/skills/upstream-layer-skills/SKILL.md`, its link in `.claude/skills/`, and one line of `AGENTS.md`.
- Layer plugins get the skill through `link-repository-skills.sh`, after they update their submodule.
