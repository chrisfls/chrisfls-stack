# Name an MCP server among the additions a skill comes before

## Why

An MCP server loads its tools into every session, used or not. Published measurements put Playwright's server at about 13,700 tokens and GitHub's at about 23,000. A skill that names a CLI or a script costs context only in the sessions that load it.

Agents already prefer the CLI without a rule: the persistent case `prefer-cli-over-mcp` in `evals/stack-principles.md`, added in #78, passes on `master`. #73 proposed a longer rule and closed unmerged for that reason. The maintainer still wants the rule kept, in its smallest form, so that a later model that drifts meets it, with one exception the maintainer added in review: an addition that is more convenient than a skill, such as an MCP server that is easier to configure than a CLI.

## What changes

- `stack-principles` adds "an MCP server" to the list under "Skills first" of what to add only when a skill cannot provide the behavior, and allows such an addition when it is more convenient than a skill. Nothing else in the skill changes.

## Impact

- `.agents/skills/stack-principles/SKILL.md`, the `skill-delivery` spec, and a change test in `evals/stack-principles/`. The test runs at medium effort, because the agents that read this repository skill work on the stack above low effort.
- It is a repository skill, so the plugin's users load nothing new.
- To undo it, revert the commit.
