# The user's own config

Read this when the mistake is one the user's own setup should prevent: a preference, an instruction file, a setting or a permission. These files belong to the user. A fix there reaches only that user's agents, so keep it there and not in a shared plugin.

## Preferences that should last

- Put a preference that should last into the file that the user's agents load first.
- Write one line for each rule, with its reason when an agent could misapply it.
- Keep the file short. A line that restates a skill the user already has is noise: name the skill instead.

## Settings and permissions

- Show the exact change before you write it, unless Git or a backup can undo it. `chrisfls-stack:continue-if-safe` says which steps need approval.
- Add a hook that makes the user approve actions only when the user asked for one.
- Never put a secret, a token or a key into a config file. Name where it lives instead.
