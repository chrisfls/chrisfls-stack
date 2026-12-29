# The agent stack

Read this when the mistake is in a skill that a plugin ships, or in a rule that a plugin's skill should have carried. The fix goes into the plugin that ships the skill, not into the project where the agent noticed the mistake.

## Find the plugin

- Pick the plugin whose skill the fix changes.
- For a new rule, pick the most widely shared plugin whose readers may see it.
- The plugin's `.claude-plugin/plugin.json` names its repository.

## Open the issue

Open one issue per class in that repository, as `chrisfls-stack:ask-before-notifying` says. It states:

- The mistake, and its evidence.
- The level picked, and why no higher level works.
- The change.
- The request that led to the mistake, quoted in the words of its session, so that a test can replay it.
- The past mistake that a new check must fail on.
- Each rule the change makes obsolete, so that it can be deleted.

## Sharpen first

- Sharpen the plugin's rule before any check, as SKILL.md's level 2 says.
- Propose a check only when the sharpened rule failed again.

## Fix both sides

- A fix to a skill goes into the plugin's `skills/`.
- It also goes into the repository skill that covers the same step, when the repository has one. Agents there may lack the plugin.
- A note alone never fixes it, because agents do not load notes.
