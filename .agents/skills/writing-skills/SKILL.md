---
name: writing-skills
description: Use when creating, renaming, splitting or changing a skill, its description, its references, an index skill or a template, or when marking a check for hurry mode.
---

# Writing skills

Read `references/skill-content.md` first, then each other file there that the change needs:

- A change to a skill, even one worded as a feature: `find-the-failure.md`.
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
- Pair each optional input, above all a "never ask the user for X", with a line that has the agent tell the user once that they can give X.
- Generalize a new rule, even if the user names one case: "same organization", not "work repository".
- Before each commit, reread each new line under its parent, and fix what reads two ways or clashes with it.
- Write plain Markdown, with headings, lists and code only.
  - Fine: a marker the skill defines, such as ⚠️, and formatting in a template or example.
- Add a rule only for a failure agents have shown, named in the commit message, when sharpening or cutting a line would not fix it.
- Give a rule its reason or scope when the agent could misapply it. Write "never" only for a true absolute, because models read it as one.
- Give one short example after "such as". Put longer or several in sub-bullets.
- Write `description` as a trigger: "Use when <situation>." Add what it gives only when that is unclear.
- Quote a frontmatter value that holds ": " or " #", or Amp loads none of the plugin.
- In skill text, name a hidden skill as `[[skill:<name>]]` and a listed one as `<plugin>:<name>`.

## Size and sources

- Keep each `SKILL.md` body, repository skills' too, to 3,000 characters. Move the rest into `references/`, and say when to read each file.
  - A longer body needs an audit with the `audit-skill-size-exceptions` repository skill, which any change to the body voids.
  - A reference file is never a skill of its own.
- Never link a page to read. Write what the agent needs in your own words. Cache a document with the `cache-docs` repository skill.
  - Fine: an address the agent acts on, such as an API endpoint. Never Wikipedia.
- Put a skill's sources, with links, and the reasons for its rules in the commit message, not the repository.
- Test a fix of a mistake that an agent made as `skill-tests` says.
