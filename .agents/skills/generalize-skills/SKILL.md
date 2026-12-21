---
name: generalize-skills
description: Use when a skill of a layer plugin holds a method that would help any user of this plugin, or when asked to publish a general version of a layer plugin's skill here.
---

# Generalize skills

A layer plugin's skill can hold a general method under data that only its readers may see, such as its repositories, hosts or people. This work writes the method into this plugin and leaves the data in the layer plugin. Work from the layer plugin's checkout, and commit as its commit skill says, this plugin's part first.

## Deliverables

1. A list of candidate skills for the layer plugin's maintainer, each with a verdict and its reason, as "Split, generator or keep" says. Done when the maintainer picks. Publish nothing they did not pick.
   - First look here for a skill that covers the method, and extend it instead.
   - Leave out a method nobody has checked, because publishing it spreads its mistakes.
2. A list of the source skill's data terms to search for before each push, kept outside both repositories. Done when it holds every name, URL, host, path, person, schedule and default value in the source skill.
3. The general skill here, with its test, as `writing-skills` and `skill-tests` say. Done when it works for a user with no layer plugin.
   - Write it from the method, in new words. Never copy the layer plugin's lines: they belong to its owners, and copied lines carry its terms.
   - Where the source skill used its data, such as a default repository, have the agent ask the user or read the project. Leave no gap.
   - Invent the examples and test prompts.
   - Give it a name unused in the layer plugin, because skill names are unique across plugins. When the source skill holds the best name, rename the source skill first.
   - Give the method's reasons in the commit message, never the source skill.
4. A leak check before each push here. Done when no match names the layer plugin's data.
   - Search the diff, commit messages, tests, pull request body and comments for each term of the list, and read each match, because a match can be an outside API's name.
   - Search them for words that tell where the method came from, such as "taken from" or "our team's plugin", which `AGENTS.md` forbids.
5. The layer plugin's remainder, once the change here merges and its submodule points at it: an override of the general skill, as `override-skills` says, with only the layer plugin's own data and steps. Bulk data goes in the override's `references/`. Remove the source skill, or turn it into the override.

## Split, generator or keep

- Split, publishing only the method here, when the data is a small part of the skill, the same for all its users, and slow to change.
- Write a generator here when the data is most of the skill, differs per user, or goes stale, such as a directory of people.
  - The generator reads the user's own sources, such as their chat or tracker, and writes the data skill into a layer plugin the user owns.
  - It leaves out what the user should not keep, such as private messages.
  - It costs more than a split.
- Keep the skill where it is when its specific part is its whole value, such as one service's runbook.
