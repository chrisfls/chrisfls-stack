<!-- covers: opencode/ scripts/install-adapter.sh scripts/check-overrides.sh scripts/check-placement.sh scripts/check-sync.sh scripts/check-subjects.sh scripts/link-repository-skills.sh scripts/session-context.sh scripts/create-layer-plugin.sh skills/create-layer-plugin/SKILL.md .agents/skills/override-skills/SKILL.md .agents/skills/override-skills/references/skill-config.md scripts/skill-config.sh .agents/skills/harness-parity/references/vendoring.md -->
# Building on chrisfls-stack

A layer plugin is a plugin that depends on chrisfls-stack. It can use chrisfls-stack's skills, add its own, and override skills of chrisfls-stack.

| To | You need |
| --- | --- |
| Make all of this in one step | [The command](#create-a-layer-plugin) |
| Build on another layer plugin | [Layers](#build-on-another-layer-plugin) |
| Name chrisfls-stack's skills from your own listed skills | [The dependency](#depend-on-chrisfls-stack) |
| Have hidden skills, load in Amp, or add session context | [The adapter](#install-the-adapter) |
| Load in Codex or Antigravity | [Manifests of your own](#codex-and-antigravity) |
| Load in OpenCode | [Config entries](#opencode) |
| Change what a skill of chrisfls-stack says | [An override](#override-a-skill) |
| Give a skill your template, sources or addenda | [Config](#give-a-skill-config) |

A layer plugin named `team-stack`, with the adapter and one skill, looks like this:

```
team-stack/
├── .claude-plugin/
│   ├── marketplace.json
│   └── plugin.json
├── amp/
│   └── index.ts              copied by install-adapter.sh
├── hooks/
│   └── hooks.json            copied
├── scripts/
│   ├── session-context.sh    copied
│   ├── skill-config.sh       copied
│   ├── read-refused-skill.sh copied
│   └── skills.sh             copied
├── skills/
│   └── team-checks/
│       └── SKILL.md
├── vendor/
│   └── chrisfls-stack/          the submodule
└── index.ts                  copied
```

## Create a layer plugin

The `create-layer-plugin` command makes a layer plugin in any harness. It runs `scripts/create-layer-plugin.sh <folder> <base Git URL>`, which you can also run from a clone of chrisfls-stack. The base is chrisfls-stack, `https://github.com/chrisfls/chrisfls-stack.git`, or another layer plugin.

The script writes what the sections below describe, and stages it without committing:

- the base as a submodule at `vendor/<base>`, where `<base>` is the last part of its URL;
- `.claude-plugin/plugin.json`, which depends on the base, and `.claude-plugin/marketplace.json`;
- `.codex-plugin/plugin.json`, `.antigravity-plugin/plugin.json` and the root `hooks.json`;
- the adapter, and links to the repository skills of every layer below;
- an index skill's template, `templates/<index>/SKILL.md`, which `skill-index.sh` writes into `skills/` once a skill joins it with `metadata: index: <index>`;
- an `AGENTS.md` that imports the base's, and a repository skill, `commit-<name>`, that commits a change in the innermost repository first.

The layer plugin takes its folder's name, because Amp names a plugin after its folder. `--index <name>` names the index skill, and `--description <text>` the layer plugin's description.

> [!NOTE]
> If the base vendors a chrisfls-stack older than the script, `check-sync.sh` reports that no skill joins the new index, until the first one does.

## Depend on chrisfls-stack

In Claude Code, name the dependency in `.claude-plugin/plugin.json`, as the plugin's name, `@`, then its marketplace's name:

```json
{
  "name": "team-stack",
  "dependencies": ["chrisfls-stack@chrisfls-stack"]
}
```

A dependency on a plugin of another marketplace also needs a line in `.claude-plugin/marketplace.json`:

```json
{
  "name": "team-stack",
  "allowCrossMarketplaceDependenciesOn": ["chrisfls-stack"],
  "plugins": [{ "name": "team-stack", "source": "./" }]
}
```

Amp has no dependencies. Install both plugins there, each as the [README's Amp steps](https://github.com/chrisfls/chrisfls-stack#amp) say for chrisfls-stack.

## Add your own skills

- Put each skill in `skills/<name>/SKILL.md`, with `name: <name>` in its frontmatter.
- Give each skill the narrowest visibility that lets it be found: hidden, with `disable-model-invocation: true` and `user-invocable: false`; a command, with only `disable-model-invocation: true`, which the user starts by name; or listed, with only `user-invocable: false`, which the agent finds from the skill list. A listed skill costs context in every session, so keep them few.
- Give every skill with `user-invocable: false` the field `disable-slash-command: true` too. Antigravity ignores the first and reads the second, and `check-placement.sh` fails when a skill has one without the other.
- In skill text, name a listed skill of chrisfls-stack by its qualified name, such as `chrisfls-stack:engineering`, and a hidden skill or a command as `[[skill:<name>]]`, without its plugin. Claude Code's Skill tool refuses a hidden skill, so a qualified name for one would be skipped. [How skills load](How-skills-load) says what the session context makes of each form.
- Give each skill a name that no skill of chrisfls-stack, or of any other plugin, has, because a shared name can hide one of the two.
- A hidden skill or a command needs the adapter to load.
- To group a skill under another in the catalog, follow [Where a skill's folder goes](How-skills-load#where-a-skills-folder-goes).

## Install the adapter

The adapter is the seven files that load a plugin's skills, and their config, in Claude Code and Amp. Without it, Claude Code still loads the layer plugin's listed skills, but its agent cannot load the hidden ones, and Amp has no `index.ts` to load the layer plugin from.

> [!WARNING]
> Each run of `install-adapter.sh` overwrites the seven files. Keep your own hooks in another file, and name it under `"hooks"` in `plugin.json`.

1. Add chrisfls-stack as a submodule: `git submodule add https://github.com/chrisfls/chrisfls-stack.git vendor/chrisfls-stack`.
2. Copy the adapter: `vendor/chrisfls-stack/scripts/install-adapter.sh .`.
3. Commit the seven files it copied.
4. After each update of the submodule, run step 2 again, and commit what changed.

The script copies `index.ts`, `amp/index.ts`, `hooks/hooks.json`, `scripts/skills.sh`, `scripts/session-context.sh`, `scripts/skill-config.sh` and `scripts/read-refused-skill.sh`.

- The copies call nothing in the submodule, so someone who installs the layer plugin does not need it.
- `install-adapter.sh --check .` changes nothing. It names each missing or stale copy and exits 1.

> [!IMPORTANT]
> Claude Code takes the layer plugin's name from `plugin.json`, and Amp from the name of its folder. Keep the two the same.

[How skills load](How-skills-load) says what each file does.

### Codex and Antigravity

`install-adapter.sh` copies nothing that Codex or Antigravity reads, except the hook that Codex shares with Claude Code. A layer plugin loads in either harness only with files of its own:

- Codex needs a `.codex-plugin/plugin.json`. Run `vendor/chrisfls-stack/scripts/codex-skill-policy.sh .` after changing which of the layer plugin's skills are hidden, because Codex ignores `disable-model-invocation`.
- Antigravity needs a `.antigravity-plugin/plugin.json` with no `"skills"` list, and a root `hooks.json` that runs `scripts/session-context.sh antigravity`.

> [!WARNING]
> Layer plugins were checked in Codex only up to the prompt, which lists their skills, and no session ran their hooks. In Antigravity they were checked only up to the install, and no session ran.

### OpenCode

OpenCode 2 reads no manifest. A user clones the layer plugin and adds its `skills/` folder under `"skills"`, and its `session-context.md`, when it has one, under `"instructions"`, in `opencode.jsonc`. The note for hidden skills in chrisfls-stack's `opencode/hidden-skills.md` covers hidden skills of every plugin, so a layer plugin needs no note of its own.

> [!WARNING]
> Layer plugins were not checked in OpenCode.

## Build on another layer plugin

A layer plugin can build on another layer plugin, such as a team's on a company's. Each layer is a Git repository that vendors the layer below it, so chrisfls-stack sits at `vendor/<base>/vendor/chrisfls-stack`, and its scripts run from there.

- Claude Code installs a dependency's own dependencies, so `plugin.json` names only the base.
- Claude Code reads `allowCrossMarketplaceDependenciesOn` only from the marketplace of the plugin being installed, so list the marketplace of every layer below:

  ```json
  {
    "name": "team-b",
    "allowCrossMarketplaceDependenciesOn": ["team-a", "chrisfls-stack"],
    "plugins": [{ "name": "team-b", "source": "./" }]
  }
  ```

- A user adds the marketplace of every layer, then installs the top one. Claude Code refuses a dependency from a marketplace the user has not added.
- Amp, Codex, Antigravity and OpenCode have no dependencies, so a user installs every layer.
- `link-repository-skills.sh . vendor/<base>` links the repository skills of every layer below, and the layer plugin's `AGENTS.md` imports the base's, which imports the layer below it in turn.
- A change to a lower layer is committed and pushed there first, then the layer plugin commits the new submodule pointer.

## Share the repository's rules

The agents that work on the layer plugin can follow chrisfls-stack's rules for developing a repository. Import its `AGENTS.md` from the layer plugin's own, and run `vendor/chrisfls-stack/scripts/link-repository-skills.sh . vendor/chrisfls-stack` to link its repository skills into the layer plugin's `.agents/skills/` and `.claude/skills/`, because neither Amp nor Claude Code reliably finds skills inside a submodule. Run it again after each update of the submodule. `link-repository-skills.sh --check` reports missing or broken links.

## Override a skill

An override is a skill of your layer plugin that an agent follows in place of a skill of chrisfls-stack. It names that skill, and lists what differs. Override a whole skill, never part of one. When you only add to a skill that has openings, [give it config](#give-a-skill-config) instead.

```markdown
---
name: team-checks
description: Use when committing or pushing in a Git repository, to run the project's checks first.
metadata:
  overrides: chrisfls-stack:pre-commit-checks
---

# Team checks

Follow [[skill:pre-commit-checks]], with these differences.

- Before each push, run `make verify`. Run no checks before a commit.
```

> [!IMPORTANT]
> Nothing redirects the name `chrisfls-stack:pre-commit-checks` to the override. An agent that loads that name gets the original.

- The agent finds the override as it finds any skill. Give it a description that fits the same situation, or name it in a listed skill or in the [session context](#add-session-context).
- Nothing picks between two layer plugins that override the same skill. The agent loads each one whose description fits.
- Indent `overrides:` by two spaces under `metadata:`, and start a line of the body with "Follow [[skill:<skill>]], with" for a hidden skill, or "Follow `<plugin>:<skill>`, with" for a listed one. `check-overrides.sh` matches that text.
- To change only one part of a skill, ask for that part to become a skill of its own in chrisfls-stack, owned by the skill it came from, then override the new skill.
- Name an override for what it changes, such as `team-checks`. When no short name says what changes, use the overridden skill's name with a prefix of your own.

## Give a skill config

Some skills leave openings for what differs by team or person, such as a template, a list of data sources or addenda. An opening is a place in the skill that config fills. A layer plugin or a user fills them with a config file. The file adds to the skill, and never replaces it or drops one of its steps. To change what a skill does, [override it](#override-a-skill).

The agent never sees which plugin or file a value came from. The skill has it run one script, which looks in each place and prints the result:

| Looked up in | An opening for one file or value, such as a template | A list, such as sources or addenda |
| --- | --- | --- |
| 1. Your own file, in `~/.config/chrisfls-stack/` | Used when it gives one | Its items are used |
| 2. Each layer plugin's `config/`, the top layer first | Used when nothing above gives one | Their items are added |
| 3. The skill itself, such as an example template | Used when nothing above gives one | Its own are always used |

### Change how the agent writes

`know-your-audience`, which shapes every text that people other than you will read, takes config. It has two openings:

| Opening | What it holds | When several files fill it |
| --- | --- | --- |
| `Shape of <destination>` | One file or one value: how a kind of text is laid out, instead of the skill's own shape. The skill may have no shape of its own for it. | The nearest file wins |
| `Addenda` | A list of more rules, for every text or for the kinds they name | They add up |

For example, write this in `~/.config/chrisfls-stack/know-your-audience.md`:

```markdown
- Shape of a chat message: three short lines, with what changes, why, and what the reader must do
- Addenda:
  - Write each date as year, month and day, such as 2026-03-09.
```

The next chat message that the agent drafts for you has three short lines: what changes, why, and what the reader must do. Every text it writes for others has its dates written as year, month and day. A layer plugin can set the same rules for a whole team, in a file of the same name in its `config/` folder.

### A skill with every kind of opening

The examples below use a made-up `changelog-entry` skill of chrisfls-stack, which adds an entry to a project's changelog. Its `## Config` section names four openings:

| Opening | What it holds | When several files fill it | Default |
| --- | --- | --- | --- |
| `Template` | One file, the shape of an entry | The nearest file wins | An example template in the skill |
| `Readers` | One value, who reads the changelog | The nearest file wins | None, so the skill asks |
| `Sources` | A list of places that say what changed | They add up | The commits of the branch, always |
| `Addenda` | A list of what else goes in an entry | They add up | Nothing |

### From a layer plugin

A team's layer plugin, `team-stack`, brings its template, its readers and a file of data sources:

```
team-stack/
└── config/
    ├── changelog-entry.md
    └── changelog-entry/
        ├── sources.md
        └── template.md
```

`config/changelog-entry.md` names them, each by its path from the `config/` folder:

```markdown
- Template: changelog-entry/template.md
- Readers: people who send invoices with the app, not its developers
- Sources: changelog-entry/sources.md
```

A person's own layer plugin, `my-stack`, depends on `team-stack`. It brings another template, which wins over the team's, and an addendum:

```markdown
- Template: changelog-entry/template.md
- Addenda:
  - End each entry with a line that names its branch, such as `Source branch: main`.
```

The agent then writes an entry in the shape of `my-stack`'s template. It words the entry for the team's readers, draws on the commits and the team's sources, and ends with the branch's name.

- A layer plugin needs only the `config/` folder for this, and no skill. Its [adapter](#install-the-adapter) notes where the plugin is at the start of each session, in `~/.local/state/chrisfls-stack/plugins/`.
- A layer wins over the plugins that its `plugin.json` depends on. When two layer plugins do not depend on each other and both give a template, name the one you want in your own file.
- A plugin that you turn off, or turn on for one project only, still gives its config in every project. To stop it, delete its file in `~/.local/state/chrisfls-stack/plugins/`.

### From the user's own file

A user without a layer plugin writes the same file, `changelog-entry.md`, in `~/.config/chrisfls-stack/`:

```markdown
- Readers: people who send invoices with the app
- Addenda:
  - End each change with the short hash of its commit.
```

Every file is optional and needs none of the others. When an opening has no value and no default, the skill asks, and offers to save the answer in this file.

### Where the files are

Every config folder has the same layout, a layer plugin's `config/` and the user's own:

| The skill is from | Its file in each config folder |
| --- | --- |
| chrisfls-stack | `<skill>.md` |
| a layer plugin | `<layer>/<skill>.md`, where `<layer>` is the plugin's name, such as `team-stack/team-report.md` |

The user's folder is `${XDG_CONFIG_HOME:-~/.config}/chrisfls-stack/`. To move it, set the environment variable `CHRISFLS_STACK_CONFIG_ROOT` to the full path of another folder. In Claude Code, a layer plugin can set it for everyone who installs it, with a `SessionStart` hook that adds a line to the file that `CLAUDE_ENV_FILE` names.

1. Put the hook in a file of its own, such as `hooks/config-root.json`, because `install-adapter.sh` writes `hooks/hooks.json`.
2. Name that file in `.claude-plugin/plugin.json`: `"hooks": "./hooks/config-root.json"`.

`hooks/config-root.json` looks like this:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "echo 'export CHRISFLS_STACK_CONFIG_ROOT=\"$HOME/.config/team-stack\"' >>\"$CLAUDE_ENV_FILE\""
          }
        ]
      }
    ]
  }
}
```

In any other harness, set it in the environment that the harness starts in, such as the shell profile. For Amp, see below. The variable does not move the files already in the old folder.

### Config in Amp

In the CLI and on a runner, an agent finds your own folder and the config of every layer plugin. An orb differs, and so does the place where you set `CHRISFLS_STACK_CONFIG_ROOT`:

- An orb has your plugins but none of the files on your computer, so it has no config folder of your own. What an agent saves there stays in that orb. Put config that you want in every orb in a layer plugin of your own, and publish it to your [personal plugins](https://ampcode.com/docs/customize/global-plugins-and-skills).
- Set `CHRISFLS_STACK_CONFIG_ROOT` on Amp's [Environment Variables page](https://ampcode.com/settings/environment-variables), where a value may use `$HOME`. It reaches every orb of yours, and each runner that you start with `--amp-env`. Any other runner sees only the variables that it was started with.

### Config in OpenCode

OpenCode runs no hook, so nothing notes where a layer plugin is. Run `scripts/skill-config.sh --register` once in your clone of each layer plugin. An update of the clone needs no second run.

### Make a skill take config

Add a `## Config` section that names the skill's openings and has the agent run `scripts/skill-config.sh`. This is the section of `changelog-entry`:

```markdown
## Config

First run `<this skill's folder>/../../scripts/skill-config.sh changelog-entry`, which prints what the user set for these:

- `Template`: use the one it prints. If it prints none, use `references/example-template.md` in this skill's folder.
- `Readers`: who reads the changelog. It has no default, so if it prints none, ask the user before you write, and offer to save the answer in the file it names. In an unattended run, stop instead, and say that it is missing.
- `Sources`, a list: read the ones it prints, on top of the commits of the branch.
- `Addenda`, a list: follow the ones it prints.
```

The script reads the names and kinds of the openings from this section, and tells the agent about any other item it finds in a config file. Never make a step of the skill an opening. `.agents/skills/override-skills/references/skill-config.md` has the rest of the rules.

## Add session context

Put a `session-context.md` at the layer plugin's root for instructions that every session needs, such as where the user's own notes are. Claude Code's hook prints the file at the start of each session, and Codex runs the same hook. The Amp adapter adds it to the first message of each thread, unless Amp's user-level `~/.config/amp/AGENTS.md` already holds the same text.

To turn on the [recommended settings](https://github.com/chrisfls/chrisfls-stack#set-it-up) for everyone who installs the layer plugin, run `vendor/chrisfls-stack/scripts/setup-instructions.sh write ./session-context.md recommended`. The text holds the short form of each skill it names, copied from the skill, so an update can change it. `check-sync.sh` then fails until you run the command again.

Every session pays for each line of it, so keep it to a few lines. Put anything that only some tasks need in a skill.

## Check the layer plugin

Run these from the layer plugin's root before each commit. Each prints one line per problem and exits 1, or prints nothing and exits 0.

```sh
vendor/chrisfls-stack/scripts/install-adapter.sh --check .
vendor/chrisfls-stack/scripts/check-overrides.sh .
vendor/chrisfls-stack/scripts/check-placement.sh .
claude plugin validate .
```

| Check | Fails when |
| --- | --- |
| `install-adapter.sh --check` | A copy of the adapter is missing or stale. |
| `check-overrides.sh` | A skill follows another plugin's skill without declaring it, or declares a skill that does not exist. |
| `check-placement.sh` | A skill's folder, a link or a manifest is wrong, as [How skills load](How-skills-load#where-a-skills-folder-goes) lists. |

`check-overrides.sh` finds chrisfls-stack by the `.claude-plugin/plugin.json` of any plugin under the folder it searches, which is the layer plugin's root, so it finds the submodule. When chrisfls-stack is elsewhere, pass the folder to search as a second argument.

> [!TIP]
> `vendor/chrisfls-stack/scripts/check-sync.sh --fetch .` runs these checks on the layer plugin and on each submodule, with the skill index, size, frontmatter, README catalog, skill map, Codex policy, context cost and skill test checks. The skill test check asks for no test: it checks the ones that the current branch adds. Once a week it also reads each harness's own list of commands, and fails when a skill that is a command has the name of a built-in one, such as `/recap`. It also reports work that is uncommitted, unpushed or not pulled, and a commit subject or pull request title that starts with a Conventional Commits type, such as `feat(scope):`, instead of a plain sentence.
