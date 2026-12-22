---
name: writing-skills
description: Use when creating, renaming, splitting or changing a skill, its description, its references, an index skill or a template, or when marking a check for hurry mode.
---

# Writing skills

Read `references/skill-content.md` first, then each other file there that the change needs:

- A new skill, or a new visibility or name: `visibility-and-names.md`.
- A new, moved or renamed skill: `placement.md`.
- An index skill, its template, or a skill that joins one: `index-skills.md`.
- A vendored or adapted skill: `vendored-skills.md`.
- A repository skill: `repository-skills.md`.
- A check that hurry mode may skip: `hurry-marks.md`.
- `skills/ai-writing-patterns`: the `update-writing-patterns` repository skill instead.

## Rules

- Teach the concept, and leave how to use it, and in what order, to the agent, except where `skill-content.md` keeps steps.
- Write short, unambiguous rules, one per line. Leave out what the agent would do anyway or its harness says.
  - Name who acts, on what and when (pattern 15 of `ai-writing-patterns`). Write the object out, not "it" or "each one".
  - A trailing purpose, such as "for the user to test it by hand", may hold the condition. Move it into the "if" clause: "if the user will test it by hand".
- Generalize a new rule, even if the user names one case: "same organization", not "work repository".
- Before each commit, reread each new line under its parent, and fix what reads two ways or clashes with it.
- Write plain Markdown, with headings, lists and code only, because decoration costs tokens. Write a table row as a list item.
  - Fine: a marker the skill defines, such as ⚠️, and formatting in a template or example.
- Add a rule only for a failure agents have shown, named in the commit message, when sharpening or cutting a line would not fix it.
- Give a rule its reason or scope when the agent could misapply it. Write "never" only for a true absolute, because models read it as one.
- Give one short example after "such as". Put longer or several in sub-bullets.
- Write `description` as a trigger: "Use when <situation>." Add what it gives only when that is unclear.
- Quote a frontmatter value that holds ": " or " #". Amp refuses it and loads none of the plugin.
- In skill text, name a hidden skill as `[[skill:<name>]]` and a listed one as `<plugin>:<name>`.

## Size and sources

- Keep the body of `SKILL.md`, after its frontmatter, to 3,000 characters. Move the rest into `references/`, and say when to read each file. Repository skills too, though `check-skill-size.sh` checks only `skills/`.
  - A longer body needs an audit with the `audit-skill-size-exceptions` repository skill, which any change to the body voids.
  - A reference file is never a skill of its own.
- Never link a page to read. Write what the agent needs in your own words, since a fetch can fail. Cache a document with the `cache-docs` repository skill.
  - Fine: an address the agent acts on, such as an API endpoint. Never Wikipedia.
- Put a skill's sources, with links, and the reasons for its rules in the commit message, not the repository.
- Test the change as the `skill-tests` repository skill says.
