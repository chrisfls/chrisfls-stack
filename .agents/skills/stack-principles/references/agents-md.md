# What stays in AGENTS.md

`AGENTS.md` loads in every session, and repositories that vendor this one import it. Move a rule to a repository skill unless one of these holds:

- It guards against harm that no later step undoes, such as a leaked secret.
- The agent would break it before it knew to load a skill, such as the branch to work on.
- It is a one-line pointer to a repository skill.

Write each line so that it reads correctly from every repository that imports it.
