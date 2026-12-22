---
name: create-layer-plugin
description: Use when the user wants to create a layer plugin, a plugin of their own that builds on chrisfls-stack or on another layer plugin.
disable-model-invocation: true
---

# Create a layer plugin

A layer plugin is a plugin in a Git repository of its own. It vendors its base, chrisfls-stack or another layer plugin, as a Git submodule, and installs beside every layer below it.

Deliver these, in order:

1. Get from the user what they have not said: the layer plugin's folder and the base's Git URL, by default `https://github.com/chrisfls/chrisfls-stack.git`.
   - The folder's name is the layer plugin's name: lowercase letters, digits and dashes, unused by any plugin the user installs.
   - Take a base URL that every user of the layer plugin can clone, such as its HTTPS URL, because the submodule keeps it.
2. Create the layer plugin with `<this skill's folder>/../../scripts/create-layer-plugin.sh [--index <name>] [--description <text>] <folder> <base URL>`. Done when it prints "created".
   - `--index` names the layer plugin's index skill, which by default takes the layer plugin's name.
   - When the script refuses, fix what it names and run it again. When it says the folder holds part of a layer plugin, delete that folder only as `chrisfls-stack:safe-delete` says.
3. Commit the staged files in the folder, after showing the user `git status`.
4. Push, when the user gives a remote: add it as `origin` and run `git push -u origin HEAD`.
5. Tell the user how to install the layer plugin, with every layer below it, in each harness they use:
   - Claude Code: `claude plugin marketplace add <URL>` for every layer, then `claude plugin install <name>@<name>`, which installs the layers below.
   - Codex: `codex plugin marketplace add <URL>` and `codex plugin add <layer>@<layer>` for every layer.
   - Antigravity: `agy plugin install <URL>` for every layer.
   - Amp: clone every layer into its own folder of Amp's plugins folder, named after the layer.
   - OpenCode 2: clone every layer, and add each one's `skills/` folder under `"skills"`, and its `session-context.md` under `"instructions"`, in `opencode.jsonc`.

Rules:

- Make the layer plugin with the script, never by hand, because its manifests, adapter and links must match the base and its chrisfls-stack.
- If `check-sync.sh` reports that no skill joins the new index, the base's chrisfls-stack is older than the script. The first skill that joins the index ends the report.
- To fill the layer plugin with a map of the user's teams or people, offer `chrisfls-stack:map-teams`.
