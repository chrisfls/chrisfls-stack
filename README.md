# chrisfls-stack

chrisfls-stack is a set of skills for coding agents in Claude Code, Amp, Codex, Antigravity and OpenCode. It covers shipping a change from request to pull request, debugging, reviewing, planning, keeping work pushed and writing for other people.

A skill is added when it is worth trying, so the set is broad rather than minimal. Most skills stay out of the agent's skill list until a skill or the user names them, so the plugin adds only about 1,000 input tokens to a Claude Code session, within its budget of 1,000. The recommended settings of [the setup](#set-it-up), which you choose yourself, add about 2,800 tokens more. [Context cost](https://github.com/chrisfls/chrisfls-stack/wiki/Context-cost) shows how to measure it.
<!-- context-cost: 3397 characters -->
<!-- context-budget: 1,000 tokens -->

## Install

> [!WARNING]
> A plugin runs code on your machine, so read it before you install it.

| You need | For |
| --- | --- |
| Bash and Git | The plugin |
| The GitHub CLI, `gh`, signed in | The skills that work with GitHub pull requests |
| Your issue tracker's tools, such as its MCP server or CLI | The skills that read tickets |

### Claude Code

```sh
claude plugin marketplace add chrisfls/chrisfls-stack
claude plugin install chrisfls-stack@chrisfls-stack
```

### Amp

> [!IMPORTANT]
> Amp takes the plugin's name from its folder, so keep the folder name `chrisfls-stack`. Amp skips a symbolic link in its plugins folder, so a link to a clone elsewhere does not load.

1. Clone the repository into Amp's plugins folder:

   ```sh
   git clone https://github.com/chrisfls/chrisfls-stack.git "${XDG_CONFIG_HOME:-$HOME/.config}/amp/plugins/chrisfls-stack"
   ```

2. Run Reload Configuration from the command palette, `thread: reload configuration` in the CLI, or restart Amp.

> [!TIP]
> To install it for one project only, clone it into that project's `.amp/plugins/chrisfls-stack` instead, and add that folder to the project's `.gitignore`.

### Codex

```sh
codex plugin marketplace add chrisfls/chrisfls-stack
codex plugin add chrisfls-stack@chrisfls-stack
```

> [!IMPORTANT]
> Codex runs a plugin's hooks only after you trust them. Open `/hooks` in Codex and trust the plugin's SessionStart hook, which tells the agent where to find the hidden skills, its PostToolUse hook, which reminds the agent to list the temporary names in a design it writes, and its two Stop hooks, which do nothing until you turn on [Keep going](#keep-going) or say yes to Questions in [the setup](#set-it-up).

### Antigravity

```sh
agy plugin install https://github.com/chrisfls/chrisfls-stack
```

T3 Code starts Antigravity with a home of its own, where that plugin is missing. On macOS and Linux, link it there too. Once you ran [the setup](#set-it-up), link its text as well:

```sh
for home in ~/.t3/userdata/providers/antigravity/*/; do
  ln -s ~/.gemini/config/plugins/chrisfls-stack "${home}config/plugins/chrisfls-stack"
  ln -s ~/.gemini/GEMINI.md "${home}GEMINI.md"
done
```

### OpenCode

> [!IMPORTANT]
> This needs OpenCode 2, the `@opencode/cli` package. OpenCode 1 ignores `disable-model-invocation`, so it would list every hidden skill.

1. Clone the repository anywhere, such as:

   ```sh
   git clone https://github.com/chrisfls/chrisfls-stack.git ~/.local/share/chrisfls-stack
   ```

2. Add the clone's `skills/` folder under `"skills"`, its two instruction files under `"instructions"`, and its plugin under `"plugins"`, in `~/.config/opencode/opencode.jsonc`:

   ```jsonc
   {
     "skills": ["~/.local/share/chrisfls-stack/skills"],
     "instructions": [
       "~/.local/share/chrisfls-stack/opencode/hidden-skills.md",
       "~/.local/share/chrisfls-stack/session-context.md"
     ],
     "plugins": ["/home/you/.local/share/chrisfls-stack/opencode/keep-going"]
   }
   ```

   The two files are the plugin's session note, which says how to load a hidden skill. The plugin is [Keep going](#keep-going), which does nothing until you turn it on. Write its path in full, because OpenCode does not expand `~` there. To install it for one project only, put the same entries in that project's `opencode.jsonc`.

### Set it up

Run `/chrisfls-stack:setup-stack` once. It asks whether you want the recommended settings or want to choose each one:

| Setting | With a yes |
| --- | --- |
| Digest | A long reply ends with a short digest. |
| Questions | The agent puts each question in one thread or file and goes on. Once nothing else can go on, it asks them together. When it leaves one in a reply anyway, a hook sends it back once to ask it with the app's question tool. |
| Answers | Each reply starts with the answer. The agent checks what it safely can, and marks the rest with the reason. |
| Push | The agent commits and pushes each step as soon as it works. |
| Plain | Replies have none of the usual signs of AI writing. |
| Initiative | The agent looks things up and takes safe steps before it asks you. |
| Audit | The agent is instructed to audit finished plans and substantial changes for silent cuts, unauthorized additions, gamed checks and unrequested rules before handback. It should cite a checkable comparison and disclose any skipped audit. Setup does not enforce completion. |

It then shows you the text, and with your yes adds it to the instructions your apps load in every conversation, such as `~/.claude/CLAUDE.md`. A script writes that text, so the same answers always give the same text. It holds the short form of each rule, and says when the agent opens the whole skill. With the recommended settings, it costs about 2,800 tokens in each session. Run it again after an update for the newest text, or to change your answers or take them back.

When you choose each one, it also asks which browser is yours on that computer, with notes such as a site you open in another one. Without an answer, an agent looks at which browsers the computer has, and takes the one where you're signed in to the site, or else the default one. An agent uses it only when a page needs your sign-ins or blocks automated browsers.

### Update or remove

| | Update | Remove |
| --- | --- | --- |
| Claude Code | Run `claude plugin marketplace update chrisfls-stack`, then `claude plugin update chrisfls-stack@chrisfls-stack`, and restart Claude Code. | Run `claude plugin uninstall chrisfls-stack@chrisfls-stack`, then `claude plugin marketplace remove chrisfls-stack`. |
| Amp | Run `git pull` in the clone, and reload the configuration. | Delete the clone. |
| Codex | Run `codex plugin marketplace upgrade chrisfls-stack`, then `codex plugin add chrisfls-stack@chrisfls-stack` again, and restart Codex. | Run `codex plugin remove chrisfls-stack@chrisfls-stack`, then `codex plugin marketplace remove chrisfls-stack`. |
| Antigravity | Run the install command again. | Run `agy plugin uninstall chrisfls-stack`. |
| OpenCode | Run `git pull` in the clone. OpenCode re-reads the instruction files, and a new session finds new skills. | Remove the plugin's entries from `opencode.jsonc`, and delete the clone. |

### Check the install

A harness can skip an instruction file without an error. After each install or update, on each machine, send one prompt in each harness that you use, to see that it loaded your instruction files and the plugin's session note. [`canary-check.md`](skills/harnesses/references/canary-check.md) has the steps.

## Quick start

Start a command with `/chrisfls-stack:<name>` in Claude Code, `$chrisfls-stack:<name>` in Codex, `/<name>` in Antigravity, `@<name>` in OpenCode, or `Use <name>` in Amp's command palette, which writes the start of a prompt for you to finish and send. For example, this explains where a project reads its settings, without changing anything:

```text
/chrisfls-stack:how where does this project read its settings?
```

| To | Run |
| --- | --- |
| Try it without changing anything | `how <question>` |
| Ship a ticket or a change to pull requests | `ship-task` |
| Continue work that stopped | `resume-work` |
| See what could break outside a change | `blast-radius` |
| Answer the feedback on your pull requests | `address-reviews` |
| Keep answering it until nothing waits on you | `babysit` |
| See your pull requests, tickets and the feedback on them | `whats-up` |

### Keep going

An agent often ends its turn with "Want me to open the pull request?" when it could have opened it. Keep going makes it sort such a step by its own rules instead of asking. It is off until you turn it on, and while it is off it starts no model and spends no tokens.

| To | Run |
| --- | --- |
| Turn it on | `keep-going on` |
| Turn it off | `keep-going off` |
| Switch it | `keep-going` |

One command covers every harness on the machine, from the next turn, with no restart. For one session or project, set the environment variable `CHRISFLS_STACK_KEEP_GOING` to `medium` or `off`, which wins over the command.

Each harness asks a model through its own sign-in. To use another one, set the variable beside it:

| Harness | Model | To use another |
| --- | --- | --- |
| Claude Code | `haiku` | `CHRISFLS_STACK_KEEP_GOING_MODEL_CLAUDE` |
| Codex | `gpt-6-luna` | `CHRISFLS_STACK_KEEP_GOING_MODEL_CODEX` |
| Antigravity | `gemini-4-hydrogen` at the effort you set | `CHRISFLS_STACK_KEEP_GOING_MODEL_ANTIGRAVITY` |
| Amp | Amp's fast classifier | `CHRISFLS_STACK_KEEP_GOING_MODEL_AMP`, as `<provider>/<model>` |
| OpenCode | the cheapest model of your default model's provider | `CHRISFLS_STACK_KEEP_GOING_MODEL_OPENCODE`, as `<provider>/<model>` |

When a turn ends on a question or an offer, the model reads that message and what you typed before it. If the agent could take the step itself, the hook sends it back once, with a note that says it comes from the hook and not from you. The agent then follows [`continue-if-safe`](skills/continue-if-safe/SKILL.md):

- It takes a step that moves the work forward and that nothing forbids.
- It drops one that gains nothing, such as one more check of what already holds.
- It asks you again when the step cannot be undone, reaches other people, merges, releases or deploys, or costs a lot, and when you told it to wait.

It stays out of plan mode. In a replay of 440 real turns, about half needed no model call and 4 in 10 were sent back.

## How the skills load

Each skill is one of three kinds. In [Skills](#skills), each group lists its listed skills first, then its commands, then its hidden skills. An emoji before a name marks a listed skill or a command:

| | Kind | In the agent's skill list | Loaded by |
| --- | --- | --- | --- |
| 🌐 | Listed | Yes | The agent, when the skill's description fits the task |
| ✨ | Command | No | You, with the command from [Quick start](#quick-start), or a skill that names it |
| | Hidden | No | A skill that names it, or you |

`engineering` is an index skill: a listed skill that points the agent to the skills of everyday engineering when their situation comes up. Some of them are commands, such as `stop-digging` and `ship-task`. Commands that you only ever start by name, such as the modes, stay out of it.

`scripts/skills.sh` prints each skill's kind. [How skills load](https://github.com/chrisfls/chrisfls-stack/wiki/How-skills-load) maps the way to each skill, and explains how each harness loads hidden skills and where a skill's folder goes.

## Skills

Each name links to the skill's instructions.

### Shipping work

| Skill | What it does |
| --- | --- |
| 🌐 [`stay-in-your-lane`](skills/stay-in-your-lane/SKILL.md) | Keep each ticket's work in its own thread, or group of threads, and leave other threads' checkouts alone. |
| 🌐 [`safe-delete`](skills/safe-delete/SKILL.md) | Ask before deleting work that no Git remote holds and that cannot be rebuilt. |
| 🌐 [`continue-if-safe`](skills/continue-if-safe/SKILL.md) | Look for the case behind a request, and run checks and act, instead of asking you. |
| ✨ [`keep-going`](skills/keep-going/SKILL.md) | Turn on or off the hook that sends the agent back when it [left a step waiting for you](#keep-going) that it could take. |
| 🌐 [`ask-before-notifying`](skills/ask-before-notifying/SKILL.md) | Draft a message, or any action that notifies people, and check it with you before it goes out. |
| ✨ [`ship-task`](skills/ship-task/SKILL.md) | Ship a ticket, or a change without one, through every branch it needs. |
| ✨ [`ship-slice`](skills/ship-slice/SKILL.md) | Take one branch from the request to a pushed branch, or to a pull request with the `pr` flag. |
| ✨ [`resume-work`](skills/resume-work/SKILL.md) | Find how far earlier work got, and continue from there. |
| ✨ [`restack`](skills/restack/SKILL.md) | Update a stack of pull requests after a branch in it changes. |
| ✨ [`whats-up`](skills/whats-up/SKILL.md) | Report the state of your pull requests and tickets, and the feedback waiting on them. |
| ✨ [`address-reviews`](skills/address-reviews/SKILL.md) | Address the feedback on a ticket and its pull requests. |
| ✨ [`address-code-reviews`](skills/address-code-reviews/SKILL.md) | Address the reviews of a pull request. |
| ✨ [`address-product-reviews`](skills/address-product-reviews/SKILL.md) | Address the questions and requests in a ticket's comments. |
| ✨ [`babysit`](skills/babysit/SKILL.md) | Address the feedback on your work in rounds, until nothing waits on you. |
| [`keep-work-pushed`](skills/keep-work-pushed/SKILL.md) | Commit each step as soon as it works, and push right after. |
| [`pre-commit-checks`](skills/pre-commit-checks/SKILL.md) | Run the project's checks before committing or pushing. |
| [`no-review-nagging`](skills/no-review-nagging/SKILL.md) | Ask each reviewer to approve a pull request once. |

### Engineering practice

| Skill | What it does |
| --- | --- |
| 🌐 [`engineering`](skills/engineering/SKILL.md) | Point the agent to the skills in this group, and to a few skills of other groups. |
| ✨ [`stop-digging`](skills/stop-digging/SKILL.md) | After two failed attempts based on one idea, test the idea before trying again. |
| ✨ [`blast-radius`](skills/blast-radius/SKILL.md) | Find what a change could break outside its diff. |
| [`no-gold-plating`](skills/no-gold-plating/SKILL.md) | Build the smallest change that solves the problem. |
| [`no-guesswork`](skills/no-guesswork/SKILL.md) | Reproduce a failure and observe the system before fixing it. |
| [`measure-twice`](skills/measure-twice/SKILL.md) | Before showing a design, look for a tool that already does the job, and check it against the user's own words. |
| [`testing`](skills/testing/SKILL.md) | Test what users of a layer can observe through its public interface. |
| [`no-false-alarms`](skills/no-false-alarms/SKILL.md) | Report only the review findings that evidence shows. |
| [`benchmarking`](skills/benchmarking/SKILL.md) | Measure before reporting a speedup or a regression. |

### Understanding and planning

| Skill | What it does |
| --- | --- |
| ✨ [`brainstorm`](skills/brainstorm/SKILL.md) | Turn a rough idea into an agreed design before work starts. For an open design, it offers to have `best-of` make several and combine them. |
| ✨ [`restate`](skills/restate/SKILL.md) | Check that the agent understood what you want. |
| ✨ [`how`](skills/how/SKILL.md) | Explain how code works and where something belongs. |
| ✨ [`why`](skills/why/SKILL.md) | Explain why code or a design is the way it is, with sources. |
| ✨ [`teach`](skills/teach/SKILL.md) | Run `how` and `why`, and combine them into one explanation. |
| ✨ [`sitrep`](skills/sitrep/SKILL.md) | Say what happened in this thread since your last message, and what waits on you. |

### Agents and harnesses

| Skill | What it does |
| --- | --- |
| 🌐 [`right-size-agents`](skills/right-size-agents/SKILL.md) | Pick each subagent's model and thinking from its job. |
| ✨ [`orchestrate`](skills/orchestrate/SKILL.md) | Lead work from one thread that starts other threads, talks with them and gathers their results. |
| ✨ [`best-of`](skills/best-of/SKILL.md) | Give several agents the same task, blind to each other, and combine what each result does best into one. `best-of 4 <task>` sets their number, two by default. `best-of 4x4 <task>` runs four agents in each of four rounds, each starting from the last result, and `best-of x3 <task>` runs two agents in each of three. |
| ✨ [`parallel-design`](skills/parallel-design/SKILL.md) | Have several agents design or redesign a screen or other visual, from the request alone. It picks which agents see the current design and which start from scratch, combines only what fits together, and runs up to three rounds while something is still weak. |
| ✨ [`dispatch-prompt`](skills/dispatch-prompt/SKILL.md) | Send a prompt to the thread that works on an issue, a pull request or a subject, or to a new one when none does, for one target or several at once. Then archive the thread that sent it when it holds no other work. |
| ✨ [`setup-stack`](skills/setup-stack/SKILL.md) | [Choose how agents work with you](#set-it-up): take the recommended settings, or say yes or no to each one. |
| ✨ [`create-layer-plugin`](skills/create-layer-plugin/SKILL.md) | Create a plugin of your own that builds on this one, or on another layer plugin. |
| [`trust-but-verify`](skills/trust-but-verify/SKILL.md) | Keep an agent's word apart from yours: check a task from another agent before a risky step, and say who made each decision. |
| [`harnesses`](skills/harnesses/SKILL.md) | Say how to do each operation in the app the agent runs in, such as Claude Code, Amp, Codex, Antigravity or OpenCode. |
| ✨ [`clean-archived-threads`](skills/clean-archived-threads/SKILL.md) | Show your archived threads by size and age, star the ones to keep, and delete the rest once you confirm. |
| [`browser-use`](skills/browser-use/SKILL.md) | Pick a browser for a page: the agent's own, or [yours](#set-it-up) when the page needs your sign-ins or blocks automated browsers. |
| [`computer-use`](skills/computer-use/SKILL.md) | Pick the tool that drives a desktop app, or your own browser. |

### Writing

| Skill | What it does |
| --- | --- |
| 🌐 [`naming-things`](skills/naming-things/SKILL.md) | Pick a clear name, and mark a new concept's name as temporary. |
| ✨ [`settle-names`](skills/settle-names/SKILL.md) | Ask for the final names of temporary ones, and rename. |
| ✨ [`unslop`](skills/unslop/SKILL.md) | Cut AI tells from any writing. |
| ✨ [`hard-unslop`](skills/hard-unslop/SKILL.md) | Run `unslop`, and also correct every pattern in `ai-writing-patterns`. |
| [`straight-answers`](skills/straight-answers/SKILL.md) | Lead each reply with the answer, the outcome or the decision needed. |
| [`tldr-digest`](skills/tldr-digest/SKILL.md) | End a long reply with a short digest. |
| [`save-your-questions`](skills/save-your-questions/SKILL.md) | Hold questions until no work can go on without you, then ask them all at once, with the app's own question tool where it has one. |
| [`know-your-audience`](skills/know-your-audience/SKILL.md) | Shape text for its reader and destination, such as a commit message, pull request or doc. [You can add rules and shapes of your own](https://github.com/chrisfls/chrisfls-stack/wiki/Building-on-it#give-a-skill-config). |
| [`ai-writing-patterns`](skills/ai-writing-patterns/SKILL.md) | List the patterns that make text read as machine-written, and when each one is fine. |

### Modes

> [!NOTE]
> A mode changes how the agent works for the rest of the conversation. Each starts off. Its command turns it on, and running the command again turns it off.

| Skill | What it does |
| --- | --- |
| ✨ [`autonomous-mode`](skills/autonomous-mode/SKILL.md) | Let the agent finish a task without you. It asks an agent instead of you, sends no messages, and postpones each step that needs your approval to the end, where it asks you. |
| ✨ [`hurry-mode`](skills/hurry-mode/SKILL.md) | Skip the slow checks that a later step still catches. |

### Lasting corrections and preferences

| Skill | What it does |
| --- | --- |
| 🌐 [`shift-left`](skills/shift-left/SKILL.md) | Move the check for each mistake that agents repeat as far left as it can go: into the project's code, the user's config, a linter or the stack. |
| ✨ [`hunt-sabotage`](skills/hunt-sabotage/SKILL.md) | Audit code, data, documents or past sessions for silent cuts, unauthorized additions or side effects, gamed checks or rules added without authority. |
| ✨ [`research-ai-trends`](skills/research-ai-trends/SKILL.md) | Research which ideas of an edition of the [AI trends newsletter](https://github.com/chrisfls/ai-trend-tracker/releases) your skills lack, and draft an issue to discuss each one. |

## Where questions go

Say yes to Questions in [the setup](#set-it-up), and agents gather their questions in one place while they work. Once no work can go on, they ask them together in the chat too. Answer in either place, and the question closes in the other. Until then, each question goes here as soon as it comes up, and the agent goes on working:

- **T3 Code, Paseo, Orca and Amp:** in one thread whose title starts with `Questions ·`, which gathers the questions of all your agents there, whichever model they run on. The first agent that needs it starts it. Each machine has its own, named after the machine and the agent that runs it, such as `Questions · laptop · Claude`. They fold together: in a group of T3 Code's sidebar, in a project named `Questions` in Paseo and Orca, and under the label `questions` in Amp. Answer there in any order, and each answer goes back to the thread that asked. In T3 Code it asks in one card, which holds only what is still open. It is a thread like any other, so it uses a mid-sized model of your plan.
- **Claude Code, Codex, Antigravity and OpenCode in a terminal:** in a Markdown file that you edit. Each reply names it while a question waits, and the agent reads it at your next message.

In Orca, a question that stops all work comes only in the chat.

An approval that can't be undone, or that other people see, always comes from the agent that needs it.

## Building on it

Another plugin can depend on chrisfls-stack, add its own skills, and override chrisfls-stack's. The `create-layer-plugin` command creates one, on chrisfls-stack or on another such plugin. [Building on chrisfls-stack](https://github.com/chrisfls/chrisfls-stack/wiki/Building-on-it) says how.

## Credits

chrisfls-stack was inspired by [pstack](https://github.com/cursor/plugins/tree/main/pstack) and [tstack](https://github.com/t3dotgg/tstack). Some skills come from pstack, as [the credits](https://github.com/chrisfls/chrisfls-stack/wiki/Credits) list. chrisfls-stack is MIT licensed; see [LICENSE](LICENSE).
