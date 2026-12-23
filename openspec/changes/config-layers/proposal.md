# Let layer plugins and users add their own template, sources and addenda to a skill

## Why

Some skills hold a general method whose details differ by team and by person. A skill that writes a weekly report comes with an example template. A team has a template and data sources of its own, and a person has their own template and a few addenda. Today a layer plugin can bring those in only with an override that restates the skill's steps, and a user without a layer plugin cannot bring them in at all.

An earlier version of this change let any config file change any setting or step of a skill. The maintainer rejected it, because config is meant to add to a skill, and that version let it replace one. In a test, a user's list erased the team's in 6 of 6 runs, and one stray line undid the skill's steps in 4 of 6.

## What changes

- A skill may name a few openings in a `## Config` section, such as `Template`, `Sources` and `Addenda`. Config files fill those openings and change nothing else. An override stays the way to change what a skill does.
- An opening for one file or one value takes the nearest one given: the user's, then the top layer's, then the default. An opening for a list takes the items of every file.
- A layer plugin fills openings in `config/<skill>.md`, which may name other files beside it, such as a template.
- A user fills them in the same file of their own folder, `${XDG_CONFIG_HOME:-~/.config}/chrisfls-stack/`, or the folder that `CHRISFLS_STACK_CONFIG_ROOT` names. A skill that a layer plugin owns has its file in a folder named after that plugin.
- Every file is optional and needs none of the others.
- At the start of each session, a plugin with a `config/` folder says where the folder is and whose config it wins over.
- The agent leaves out whatever else a config file says, and names it in its reply.

## Impact

- `scripts/session-context.sh` prints one more line, only for a plugin with a `config/` folder. chrisfls-stack has none, so its sessions cost the same. A layer plugin gets the line once it reruns `install-adapter.sh`.
- `amp/index.ts` links the running version's `config/` from the cache folder that Amp gives each plugin, and only for a plugin that has config.
- `.agents/skills/override-skills/SKILL.md`, a new reference beside it, and `docs/Building-on-it.md` describe the convention, with a made-up skill, `changelog-entry`, that no user installs.
- `scripts/skill-test.sh` loads test-only skills and made-up layer plugins, runs a setup script that a test names, and grants the Read tool by name. Without that grant, the sandbox denied 12 of 20 reads of the plugin's files in a test that allows Bash.
- No installed skill takes config yet, so users see nothing new until one does.
- To undo it, revert the commits.
