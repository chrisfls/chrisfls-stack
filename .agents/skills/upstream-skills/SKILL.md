---
name: upstream-skills
description: Use when a skill of an add-on holds a method that would help any user of this plugin, or when asked to publish a general version of an add-on's skill here.
---

# Upstream skills

An add-on's skill can hold a general method under data that only the add-on's users may read, such as its repositories, hosts or people. This work moves the method here and leaves the data in the add-on. Work from a checkout of the add-on.

## Deliverables

1. A list of candidate skills for the add-on's maintainer, each with a verdict and its reason, as "Split, generator or keep" says. Done when the maintainer picks. Publish nothing they did not pick.
   - First look here for a skill that already covers the method, and extend that skill instead.
   - Leave out a method nobody has checked, because publishing it spreads its mistakes.
2. A list of the source skill's data terms to search for before each push, kept outside this repository. Done when it holds every name, URL, host, path, person, schedule and default value in the source skill.
3. The general skill here, with its test, as `writing-skills` and `skill-tests` say. Done when it works for a user with no add-on.
   - Write it from the method, in new words. Never copy the add-on's lines: they belong to its owners, and copied lines carry its terms.
   - Where the source skill used its data, such as a default repository, have the agent ask the user or read the project. Leave no gap.
   - Invent the examples and test prompts.
   - Give it a name no skill of the add-on has, because skill names are unique across plugins. When the source skill holds the best name, rename the source skill first.
   - Give the method's reasons in the commit message, never the source skill.
4. A leak check before each push here. Done when no match names the add-on's data.
   - Search the diff, the commit messages, the tests, the pull request body and its comments for each term of the list, and read each match, because a match can be an outside API's name.
   - Search them for words that point at a source, such as "add-on", "override" or "extracted from", because nothing here may show that the add-on exists.
5. The add-on's remainder, once the change here merges and the add-on's submodule points at it: an override of the general skill, as `override-skills` says, with only the add-on's data and its own steps. Bulk data goes in the override's `references/`. Remove the source skill, or turn it into the override.

## Split, generator or keep

- Split, publishing only the method here and leaving the data in the add-on, when the data is a small part of the skill, the same for all the add-on's users, and slow to change.
- Write a generator here when the data is most of the skill, differs per user, or goes stale, such as a directory of people.
  - The generator reads the user's own sources, such as their chat or tracker, and writes the data skill into a layer the user owns, such as their own add-on.
  - It leaves out what the user should not keep, such as private messages.
  - It costs more than a split.
- Keep the skill in the add-on when its specific part is its whole value, such as one service's runbook.
