<!-- covers: opencode/ hooks/ hooks.json index.ts amp/ scripts/session-context.sh scripts/skills.sh scripts/skill-map.py scripts/check-placement.sh scripts/codex-skill-policy.sh .agents/skills/harness-parity/references/skill-delivery.md -->
# How skills load

chrisfls-stack assumes that an agent has ADHD. Everything in the agent's context competes for its attention. So the design goal is to hide each thing until the moment the agent needs it. A session starts with a short note and the descriptions of the listed skills, about 1,000 tokens in Claude Code. The recommended settings of [the setup](https://github.com/chrisfls/chrisfls-stack#set-it-up) add about 2,800 tokens of rules that should hold from the first turn. [Context cost](Context-cost) shows both, and so do the drawings below. Each skill then names the next ones at the step that needs them, and the agent opens a skill's reference files last.

## The way to each skill

[![The shortest way to each skill, from left to right. The skills in view in every session come first, then the ones that an agent finds after opening one, two and three files. Below them stand the skills that only the recommended setup puts in view, and the commands that only you start.](https://raw.githubusercontent.com/chrisfls/chrisfls-stack/master/docs/skill-paths.svg)](https://raw.githubusercontent.com/chrisfls/chrisfls-stack/master/docs/skill-paths.svg)

The ways start at three dots:

- **agent:** what every session has in view. These are the descriptions of the listed skills, and the few hidden skills that the session note names.
- **setup:** what comes into view only if you ran the setup and took the recommended settings. Its text names more skills, and holds the main rules of most of them. Without it, an agent finds these skills later, or only once you start a command.
- **you:** the commands that no agent finds until you start one.

The color follows a skill that is in view to everything it leads to. The dot tells the kind of skill:

- **Listed**, a bright dot: the agent loads the skill when its description fits the task.
- **Command**, a ring: you can start the skill by name, and so can a skill that names it.
- **Hidden**, a dim dot: the agent opens the skill only when something in its context names it.

## Every link between skills

The drawing above leaves out each name that is not on the shortest way. This graph shows them all, with the same dots and colors. Skills that name each other lie close together, and a dot grows with the number of skills that name it. Click the graph to open it on its own, and point at a skill to see only its arrows, with their skills in a tooltip.

[![A graph of the skills. Each skill is a dot, with arrows to the skills that it names. Arrows also lead from a dot for the agent to the skills in view in every session, from a dot for the setup to the skills that its text names, and from a dot for you to the commands that only you start.](https://raw.githubusercontent.com/chrisfls/chrisfls-stack/master/docs/skill-map.svg)](https://raw.githubusercontent.com/chrisfls/chrisfls-stack/master/docs/skill-map.svg)

A bright arrow is on the shortest way to a skill, and a faint one is any other name. A dotted one stands only in a reference file, so the agent opens one more file to read it.

## Find a skill that agents miss

`scripts/skill-map.py` makes both drawings from the skills' own text, and reports three kinds of skill. It assumes the recommended setup:

| Report | What it means | What to do |
| --- | --- | --- |
| Lost | Nothing leads to the skill, so no agent ever finds it. Both drawings show it in red. | Name it as `[[skill:<name>]]` in the skill whose step needs it. The report lists the lines that say its name in another form, and each misspelled one. |
| Hard to find | The agent opens two files or more, and only one skill that it can reach names this one. The graph shows it in amber. | Nothing, when agents find it in time. Otherwise, name it nearer to the start. |
| Needs you | No agent gets there until you start a command. | Nothing, when only you should start it. Otherwise, name it in a skill that agents reach. |

To see why agents miss one skill, print the shortest way to it and every skill that names it, with files and lines:

```sh
scripts/skill-map.py --ways babysit
```

```text
babysit (command): an agent opens 3 files first.

Shortest way: agent > stay-in-your-lane > harnesses > babysit
```

`scripts/check-sync.sh` fails when a skill is lost, when a name fits no skill, and while a drawing is out of date.

## Hidden skills

A hidden skill sets `disable-model-invocation: true`, which keeps it out of the agent's skill list until a skill or the user names it. A command is a hidden skill that the user can also start by name. The idea comes from [pstack](https://github.com/cursor/plugins/tree/main/pstack). Claude Code, Amp, Codex, Antigravity and OpenCode each need their own way to load a hidden skill by name. Skills name a hidden skill as `[[skill:<name>]]`, without its plugin, because skill names are unique across plugins, and each plugin's session context says what that form means in the harness.

`scripts/skills.sh` prints one line per skill: its name, `hidden` or `listed`, `command` or `none`, and its folder.

## In each harness

| | Claude Code | Amp | Codex | Antigravity | OpenCode 2 |
| --- | --- | --- | --- | --- | --- |
| Manifest, and where the plugin's name comes from | `.claude-plugin/plugin.json` | None: the name of the plugin's folder | `.codex-plugin/plugin.json` | `.antigravity-plugin/plugin.json` | None: your `opencode.jsonc` |
| Skills it registers | `skills/<name>/SKILL.md` | Every skill, from the folders that `scripts/skills.sh` prints | Every `SKILL.md` under `skills/` | `skills/<name>/SKILL.md` | `skills/<name>/SKILL.md`, from the folder you list under `"skills"` |
| Session context loader | The SessionStart hook in `hooks/hooks.json`, which runs `scripts/session-context.sh` | `amp/index.ts`, which the `index.ts` at the plugin's root exports | The same hook in `hooks/hooks.json`, which Codex runs only after you trust it in `/hooks` | The root `hooks.json`, which runs `scripts/session-context.sh antigravity`, the same text as JSON | The two files you list under `"instructions"`: `opencode/hidden-skills.md` and `session-context.md` |
| What the context says | `[[skill:<name>]]` means: read the `SKILL.md` in the folder named after the skill under `skills/`, never with the Skill tool, and give that path to a subagent that needs the skill | `[[skill:<name>]]` means: load it with the skill tool, though the skills list leaves it out | The same as Claude Code | The same as Claude Code | `[[skill:<name>]]` means: load it with the skill tool by its ID, though the skills list leaves it out |
| How a hidden skill stays out of the list | `disable-model-invocation: true` | The adapter registers it with `listed: false` | Codex ignores that field. `agents/openai.yaml` in the skill's folder sets `allow_implicit_invocation: false`, which `scripts/codex-skill-policy.sh` writes | `disable-model-invocation: true` | `disable-model-invocation: true`, which OpenCode 1 ignores |
| How a hidden skill loads | The agent reads its file. The Skill tool refuses a hidden skill and tells the agent not to do its work by other means, so a skill that named it as `plugin:name` would be skipped. When an agent calls it anyway, the PostToolBatch hook in `hooks/hooks.json`, which runs `scripts/read-refused-skill.sh`, tells it the file to read | Amp's skill tool loads it by its qualified name | The agent reads its file | The agent reads its file | OpenCode's skill tool loads it by its ID |
| How you start a command | `/<plugin>:<name>` | A `Use <name>` entry in the command palette | `$<plugin>:<name>` | `/<name>`, for each skill without `disable-slash-command: true`, which every skill with `user-invocable: false` sets | `@<name>` in a prompt |

The session hook also notes the plugin's folder in `~/.local/state/chrisfls-stack/plugins/`, so that a skill that takes [config](Building-on-it#give-a-skill-config) finds what each plugin sets. OpenCode runs no hook, so there [you note it once yourself](Building-on-it#config-in-opencode).

When a turn ends with a question in the reply, `scripts/question-in-chat.sh` sends the agent back once, to ask it with the app's own question tool or [put it aside](https://github.com/chrisfls/chrisfls-stack#where-questions-go), if you said yes to Questions in [the setup](https://github.com/chrisfls/chrisfls-stack#set-it-up). It runs as a hook in Claude Code, Codex and Antigravity, and from the Keep going plugin of OpenCode. It does not run in Amp yet.

> [!NOTE]
> Reading a file outside the session's folder needs permission, and an installed plugin is outside it. Claude Code asks for the permission unless the permission mode or the settings allow the read. `claude -p` refuses the read without `--add-dir <plugin folder>`.

## Where a skill's folder goes

Every skill lives in `skills/<name>/`, so its path follows from its name, and every harness registers it without a list in the manifest. Only the sections of the `README.md` catalog group the skills.

A skill can have a parent, which is another skill of the same plugin that runs it or routes to it. The catalog lists the skill in its parent's section. A skill's parent is the first of these that applies:

1. The skill that `owner: <skill>` names, under `metadata:` in its frontmatter.
2. For a vendored skill, whose file must stay as its source has it, the parent in its row of `vendor/owners.tsv`: the skill, a tab, its parent.
3. Its index skill, when the skill is hidden and is not a command, and the plugin has a `templates/<index>/SKILL.md`. A skill names its index skill with `index: <skill>` under `metadata:`, or, for a vendored skill, in its row of `vendor/index.tsv`.

`scripts/check-placement.sh <plugin root>` fails when:

- Two skills share a name, or a skill is not in `skills/<name>/`.
- A parent does not exist.
- A parent never names a skill it groups as `[[skill:<name>]]` or `<plugin>:<name>`, in its `SKILL.md` or its references.
- `.claude-plugin/plugin.json` or `.antigravity-plugin/plugin.json` lists skill folders under `"skills"`.
- `.claude-plugin/plugin.json` or `.claude-plugin/marketplace.json` sets `"version"`. Claude Code updates a plugin only when its version changes, and without one it takes the commit SHA, so each commit is a new version.
- A relative path in a Markdown file under `skills/` does not resolve from that file's folder.
- A relative link in `README.md` does not resolve from that file's folder, or its anchor names no heading of the Markdown file it points to.
- A destination in `vendor/sources.tsv` does not exist, or `vendor/owners.tsv` names a skill that does not exist. `vendor/sources.tsv` lists the files that `scripts/vendor-fetch.sh` copies from other repositories.

`scripts/codex-skill-policy.sh --check` is a separate check, which `scripts/check-sync.sh` runs: it fails when a hidden skill has no `agents/openai.yaml`, a listed skill keeps one, or one differs from what the script writes. Run the script without `--check` after changing a skill's visibility.
