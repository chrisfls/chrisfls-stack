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
- `know-your-audience`, which shapes every text that other people read, is the first installed skill to take config. Its openings are `Shape of <destination>`, one file or value for each destination, and `Addenda`, a list of more rules.
- A skill that takes config has its agent run a new script, `scripts/skill-config.sh`, first. The script finds the files, picks each value, adds up the lists and prints only the result, so neither the skill nor the agent deals with layers. `install-adapter.sh` copies it into layer plugins, for skills of their own.
- At the start of each session, each plugin's hook notes where the plugin is, for that script. The note adds nothing to the session.
- The script passes on nothing that fits no opening, and says what it ignored. The agent leaves out an addendum that would cancel a rule of the skill. The reply names both.

## Impact

- `hooks/hooks.json`, `hooks.json` and `amp/index.ts` run `scripts/skill-config.sh --register` at the start of a session, which writes one small file in `~/.local/state/chrisfls-stack/plugins/`. The session context stays the same. A layer plugin does this once it reruns `install-adapter.sh`.
- A plugin that the user turns off, or turns on for one project only, still gives its config in every project, until its note or its folder is deleted.
- `.agents/skills/override-skills/SKILL.md`, a new reference beside it, and `docs/Building-on-it.md` describe the convention, with a made-up skill, `changelog-entry`, that no user installs.
- `scripts/skill-test.sh` loads test-only skills and made-up layer plugins, runs a setup script that a test names, and grants the Read tool by name. Without that grant, the sandbox denied 12 of 20 reads of the plugin's files in a test that allows Bash.
- Before it writes a text for other people, an agent runs the script, one more command in each conversation that writes one. With no config file, the script says so in one line, and the text comes out as before. Where Claude Code asks before it runs a command, it asks for this one too.
- `know-your-audience` was near its size limit, so other lines of it are shorter. It loses no rule.
- `docs/Building-on-it.md` shows an override with a made-up `team-checks`, because its old example, a rule for commit subjects, now fits config better.
- To undo it, revert the commits.
