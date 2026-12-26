## ADDED Requirements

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
