---
name: map-teams
description: Use when the user wants a skill that knows their company's teams or people, such as who owns what or whom to ask, or wants to refresh one that this command wrote.
disable-model-invocation: true
metadata:
  owner: create-layer-plugin
---

# Map teams

Write up to two skills from what the user's own accounts can read: a team map and a people directory. This command ships only the method. The data stays in the skills it writes.

1. Settle these with the user, in one message, leaving out what they already said:
   - Which skills: the team map, the people directory, or both.
   - Where each one goes: a plugin of the user's own, by default. When they have none, `chrisfls-stack:create-layer-plugin` creates one.
   - Who can read that place.
   - Whether an agreement or policy keeps company or personal data out of it. If one does, write only how to look the data up, never the data.
2. Read `references/sources.md`, and collect from each source the user can reach. Only read, never change a source. List each source you could not reach.
3. Read `references/output.md`, and draft each skill as it says.
4. Show the user each draft, with its destination, who can read it, the facts that sources disagree on, and what no source answered. Write nothing until they approve.
5. Write the skills. In a layer plugin, follow its own rules for adding a skill. Commit or push only when the user asks.

## Refresh

When the skill exists, read its "Sources" section, collect again from those sources, and show only what changed. Keep the "Kept by hand" section as it is, and point out each line there that a source now contradicts. Then go on from step 4.

## Rules

- Take each fact from a source, never from a guess. A name alone does not tell a person's role, team or pronouns.
- Collect only the fields that `references/output.md` lists, even when a source shows more.
- In an unattended run, write nothing, and reply with the drafts and what is missing.
