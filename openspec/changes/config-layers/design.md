# Design

## 1. Config adds to a skill and never replaces it

The maintainer set the model with an example. A weekly report skill has an example template. A team's layer brings its own template and a reference file of data sources. A person's layer brings another template, which wins over the team's, and a reference file of addenda.

- Chosen: the skill names its openings, and config fills only those. The skill's author decides what may differ, and the steps stay whole.
- Chosen: the agent leaves out whatever else a config file says, and names it in its reply, so that a user learns why a line had no effect.
- Lost: every setting and step may change, as in the first version of this change. A user's list erased the team's in 6 of 6 runs, and a line that skipped the steps undid the skill in 4 of 6.
- Chosen: `scripts/skill-config.sh` passes on only what fits an opening that the skill names, so an unknown item never reaches the agent as an instruction.

## 2. Two kinds of opening

- Chosen: one file or value comes from the nearest file that gives one, and the items of a list add up. A template cannot be merged from two halves, while the sources of a team and of a person are both wanted.
- Lost: a list that replaces the one below it. A person who adds one source would have to copy the team's list, and would miss its later changes.
- Lost: a way to remove an item that a layer plugin added. Nobody has needed it. An override can do it.

## 3. Layers stay out of sight

The maintainer asked for a skill that only says "load the template from here, or else use the sample", with the layers invisible. So the skill has the agent run one command, and the agent gets the result.

- Chosen: `config/<skill>.md` in each layer plugin. A layer that only adds a template needs no skill for it.
- Chosen: each plugin's session hook notes the plugin's folder in `~/.local/state/chrisfls-stack/plugins/<plugin>`, because no plugin can know where the others are installed. `scripts/skill-config.sh` reads the notes, and orders the plugins by what each manifest depends on.
- Lost: a line in the session context that names each plugin's config folder, which the agent passed to the script. This was the version before this one. The skill needed three sentences about folders and which one wins. In 24 runs with two layers and a user, the agent read `know-your-audience` 21 times and ran the script in 18. With the notes, it ran the script in all 21. The line also cost about 150 characters in each session, needed a link in Amp's cache folder to survive an update, and never reached a subagent.
- Lost: noting the folder from `scripts/session-context.sh`. That script also runs in temporary copies of a plugin, such as to print the text for Amp's user-level `AGENTS.md`, and the note would name a folder that is soon gone.
- Lost: a symlink in place of the note. `mv` cannot replace a link to a folder the same way on macOS and Linux.
- Lost: an override that names a settings file, as in the first version. Each layer needs a skill of its own just to point at a file, and an agent that loads the skill by its own name misses them all.
- ⚠️ The notes are for the whole machine, not for one session. A plugin that the user turns off, or turns on for one project only, still gives its config in every project, until its note or its folder is deleted.
- ⚠️ When two projects load different versions of one plugin, the note leads to the version that loaded last.
- OpenCode runs no session hook, so its users run `scripts/skill-config.sh --register` once in their clone of each layer plugin.
- ⚠️ Two layer plugins that do not depend on each other have no order. The user's file settles which template to use.

## 4. The user's folder

The maintainer set its shape in review: a root that an environment variable can change, an optional folder for a layer plugin, then the skill's file.

- Chosen: `${XDG_CONFIG_HOME:-~/.config}/chrisfls-stack/`, one folder for the whole stack.
- Chosen: `CHRISFLS_STACK_CONFIG_ROOT` holds a full path, so that the folder can be anywhere, such as in a repository of dotfiles.
- Chosen: `<layer>/<skill>.md` for a skill that a layer plugin owns, in every config folder. Two plugins may own skills of the same name, and one rule for all folders lets a file move from the user's folder to a layer plugin unchanged.
- Chosen: the script reads the variable. An agent that reads a path with a default in it may use the default, and never look at the variable.
- ⚠️ An Amp orb is a cloud machine with the user's plugins and none of their files, so it has no user's folder. A layer plugin that only the user installs holds their config there.
- ⚠️ In Amp no plugin sets the variable. The user sets it in Amp's settings, which reach orbs, and runners started with `--amp-env`.
- Lost: the harness's own folder, such as `~/.claude/`. A user who works in two harnesses would keep two copies.

## 5. A script combines the files

- Chosen: a Markdown list, `- <Opening>: <value>`. Prose values need no quoting, and a few lines of `awk` read it.
- Chosen: the script reads the openings, and which of them are lists, from the skill's own `## Config` section, so that no second file declares them.
- Chosen: when a value names a file, the script prints the text of the file. When it printed the path, Sonnet left the file unread in 2 of 8 runs.
- Chosen: the line about addenda to leave out comes before the values. Below them, Haiku obeyed a config file that tries to replace the skill in 4 of 24 runs, against 2 of 24.
- Chosen: when an opening has no value and no default, the skill asks, and offers to save the answer in the user's file. In an unattended run it stops with the list of what is missing.
- Chosen: the skill always has the agent run the script, not only when there is config. When the skill left that to the agent, it ran the script in 5 of the 9 runs in which it read the skill.
- Lost: the agent merges the files itself, as in the versions before this one. The skill or the script then had to explain what wins, and the agent saw every file.
- Lost: a hidden skill, `skill-config`, that holds the rules for combining files, which the maintainer had approved. When `know-your-audience` pointed to it, the agent often skipped it. The test with two layers and a user passed in 0 or 1 of 6 runs in Haiku at low effort, for each of four wordings, and in 3 of 6 in Sonnet.
- Lost: a rule in the session context to read the config of each skill the agent loads. It passed in 0 of 6 runs.

## 6. The first skill that takes config

The maintainer asked why the change touched almost nothing in `skills/`, and approved `know-your-audience` as the first skill to take config. Without config, a team that only adds rules to it has to override the whole skill, and an agent that reads the skill by its own name misses those rules.

- Chosen: two openings. `Addenda` holds what a team or a person adds. `Shape of <destination>` holds the layout of one kind of text, because a shape is chosen, not added up, and a layer may bring one for a destination the skill does not list.
- ⚠️ In about 1 of 8 runs with Haiku, the agent never opens `know-your-audience`, though `ask-before-notifying` names it, and then uses no config. This change leaves that pointer as it was. With the wording that pull request #133 gives the pointer, the agent opened the skill in all 48 runs.
- Chosen: the brief of the subagent that corrects a finished text carries the addenda, because it might otherwise correct away what an addendum asks for.
- Chosen: what a repository says about a destination still wins over config, as it wins over the skill.
- Lost: only `Addenda`. A layer's shape may contradict the skill's own, such as a note that names a pull request by number where the skill asks for a link, and an addendum that contradicts the skill is left out.
- Lost: one opening for all shapes, `Shapes`, as a list. Lists add up, so two layers' shapes for one destination would both apply.

## 7. The example and its tests

- `changelog-entry` stays, because it has every kind of opening: one with a default, one without, and two lists. `know-your-audience` has no opening that must be filled.
- The example is a made-up `changelog-entry` skill in `evals/fixtures/skills/`, which `scripts/skill-test.sh` copies into the test copy of the plugin only for that skill's own tests. No user loads it.
- `claude plugin eval` loads one plugin. The made-up layer plugins in `evals/fixtures/layers/` therefore sit inside the test copy, and a hook runs what the session hook of each one would run, from its own folder.
- `fixture: <name>` runs `evals/fixtures/<name>.sh` after the fixture repository, to write a user's file, set variables through `$HOME/.session-env`, and name layer plugins in `$HOME/.session-layers`.

## Provisional names

- "Opening", for a place that config fills
- `scripts/skill-config.sh`, its `--register`, the folder `~/.local/state/chrisfls-stack/plugins/`, and `Shape of <destination>` and `Addenda`, the openings of `know-your-audience`
- `Template`, `Readers`, `Sources` and `Addenda`, the openings of the example skill `changelog-entry`
- `references/skill-config.md`, the convention's file in `override-skills`
- `team-checks`, the made-up override in `docs/Building-on-it.md`
- `evals/fixtures/skills/` and `evals/fixtures/layers/`, with the made-up plugins `team-stack` and `my-stack`
- `config-layers`, `config-too-much`, `config-shape` and `config-rule-breaker`, the setup scripts, and `.session-env` and `.session-layers`, the files they write
