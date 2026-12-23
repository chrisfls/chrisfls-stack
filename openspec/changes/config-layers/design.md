# Design

## 1. Config adds to a skill and never replaces it

The maintainer set the model with an example. A weekly report skill has an example template. A team's layer brings its own template and a reference file of data sources. A person's layer brings another template, which wins over the team's, and a reference file of addenda.

- Chosen: the skill names its openings, and config fills only those. The skill's author decides what may differ, and the steps stay whole.
- Chosen: the agent leaves out whatever else a config file says, and names it in its reply, so that a user learns why a line had no effect.
- Lost: every setting and step may change, as in the first version of this change. A user's list erased the team's in 6 of 6 runs, and a line that skipped the steps undid the skill in 4 of 6.
- Lost: a check by a script that refuses unknown openings. The agent reads the files anyway, and in the tests it left the unknown ones out.

## 2. Two kinds of opening

- Chosen: one file or value comes from the nearest file that gives one, and the items of a list add up. A template cannot be merged from two halves, while the sources of a team and of a person are both wanted.
- Lost: a list that replaces the one below it. A person who adds one source would have to copy the team's list, and would miss its later changes.
- Lost: a way to remove an item that a lower layer added. Nobody has needed it. An override can do it.

## 3. A folder in each plugin, named by the session context

- Chosen: `config/<skill>.md` in each layer plugin. A layer that only adds a template needs no skill for it.
- Chosen: each plugin's own session hook prints the folder's path, because no plugin can know where the others are installed. The line adds about 150 characters to each session for each layer plugin that has config, and nothing for the others.
- Chosen: the line says whose config the plugin wins over, from the dependencies in its manifest. The hooks of several plugins run on their own, so their lines come in any order. When the line said only which plugin it builds on, the lower layer's template won in 3 of 6 runs of a test that printed the top layer first. With "wins over", the top layer's won in all 17 runs that wrote an entry.
- Lost: an override that names a settings file, as in the first version. Each layer needs a skill of its own just to point at a file, and an agent that loads the skill by its own name misses them all.
- Chosen: in Amp, the line names a link in the cache folder that Amp gives each plugin, and the adapter points the link at the version that runs. Amp keeps each version of a published plugin in a folder with a hash in its name. A user may also keep the session context in Amp's user-level `AGENTS.md`, which is all an agent has in a first turn that starts before the plugins are ready. In one runner's log, 38 of 54 threads started that way. With a path into the plugin's own folder, that turn got a dead path, and later turns got the whole context twice.
- Lost: leaving the config line out of `AGENTS.md`. In that first turn the agent would then use the skill's defaults, and nobody would know.
- Lost: a copy of the folder in place of the link. It could fall behind the plugin.
- ⚠️ When two projects load different copies of one plugin in Amp, the link leads to the copy that loaded last.
- ⚠️ A subagent gets no session context, in Amp or in Claude Code, so it finds a layer's config only when the main agent gives it the folder.
- ⚠️ OpenCode runs no session hook, so there an agent finds only the user's file.
- ⚠️ Two layer plugins that do not depend on each other have no order. The user's file settles which template to use.

## 4. The user's folder

The maintainer set its shape in review: a root that an environment variable can change, an optional folder for a layer plugin, then the skill's file.

- Chosen: `${XDG_CONFIG_HOME:-~/.config}/chrisfls-stack/`, one folder for the whole stack.
- Chosen: `CHRISFLS_STACK_CONFIG_ROOT` holds a full path, so that the folder can be anywhere, such as in a repository of dotfiles.
- Chosen: `<layer>/<skill>.md` for a skill that a layer plugin owns, in every config folder. Two plugins may own skills of the same name, and one rule for all folders lets a file move from the user's folder to a layer plugin unchanged.
- Chosen: the skill gives a command that prints the folder. An agent that only reads a path with a default in it may use the default, and never look at the variable.
- ⚠️ An Amp orb is a cloud machine with the user's plugins and none of their files, so it has no user's folder. A layer plugin that only the user installs holds their config there.
- ⚠️ In Amp no plugin sets the variable. The user sets it in Amp's settings, which reach orbs, and runners started with `--amp-env`.
- Lost: the harness's own folder, such as `~/.claude/`. A user who works in two harnesses would keep two copies.

## 5. The agent reads the files

- Chosen: a Markdown list, `- <Opening>: <value>`. The agent merges the files itself, so no parser is needed, and prose values need no quoting.
- Chosen: when an opening has no value and no default, the skill asks, and offers to save the answer in the user's file. In an unattended run it stops with the list of what is missing.
- Chosen: each configurable skill carries the lines that say how to read config. When a second skill takes config, they move to a hidden skill that both name.

## 6. The example and its tests

- The example is a made-up `changelog-entry` skill in `evals/fixtures/skills/`, which `scripts/skill-test.sh` copies into the test copy of the plugin only for that skill's own tests. No user loads it.
- `claude plugin eval` loads one plugin. The made-up layer plugins in `evals/fixtures/layers/` therefore sit inside the test copy, and a hook runs the session context of each one from its own folder, top layer first, as the hooks of installed plugins may.
- `fixture: <name>` runs `evals/fixtures/<name>.sh` after the fixture repository, to write a user's file, set variables through `$HOME/.session-env`, and name layer plugins in `$HOME/.session-layers`.

## Provisional names

- "Opening", for a place that config fills
- `Template`, `Readers`, `Sources` and `Addenda`, the openings of the example skill `changelog-entry`
- `references/skill-config.md`, the convention's file in `override-skills`
- `evals/fixtures/skills/` and `evals/fixtures/layers/`, with the made-up plugins `team-stack` and `my-stack`
- `config-layers` and `config-too-much`, the setup scripts, and `.session-env` and `.session-layers`, the files they write
