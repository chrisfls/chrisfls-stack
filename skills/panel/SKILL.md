---
name: panel
description: Use when you have a question for the user, or results, pictures or recordings for them to review, on a machine with a panel beside the chat.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
---

# Panel

The panel is a window beside the chat, for questions and results. `panel.sh` below is `<this skill's folder>/../../scripts/panel.sh`.

While you use the panel, skip [[skill:save-your-questions]], even when a mode turns it on. When `panel.sh` exits with 3, or you can't run commands, there is no panel: follow that skill instead.

## Questions

- **Approval of a step that can't be undone or that other people see:** never in the panel, where any program on the computer can answer. Use your built-in tool, or else end your last reply with it, under `### ⚠️ Your approval: <the step>`.
- **Nothing else can go on without the answer:** ask with the built-in tool, together with the questions you hold and those still open in the panel. Take those out first, with `panel.sh withdraw <short-name>`, and leave there any that it does not withdraw. Without a built-in tool, ask in the panel and end your turn.
- **The answer can change work under way, yours or a subagent's, and other work can go on:** ask in the panel at once, never with the built-in tool, which would stop all work. Put off what the answer can change, so that nobody builds the wrong thing, and do the rest.
- **The answer changes nothing under way**, such as when finished work ships: hold the question until nothing else can go on.
- A subagent reports its question to you, and you ask it. Never settle a choice that the user calls theirs.

Pipe the question into `panel.sh ask <short-name>`:

```markdown
<The question>

<What you found, why only the user can decide it, and what the answer changes>

Holds up: <the work that waits for it>

- [ ] <Choice> — <what the user gains and loses>
- [ ] <Choice> — <what the user gains and loses>

Recommended: <Choice>
```

- When the user would see the difference, give each choice its picture: `- [ ] <Choice> — ![<Choice>](/absolute/path.png) <what changes>`.
- An answer comes in as a message, but only once your turn ends. Run `panel.sh open`, which lists the answers, before you start work that a question holds up, and before you end a turn.

## Results

- Run `panel.sh request "<what the user asked, in a few words>"` after each message that the user wrote, never after a subagent's report.
- Run `panel.sh did changed|found|failed|next "<one result>"` for each result as it comes, with `file:line` for code.
- Run `panel.sh show "<what to look at>" <file>...` for screenshots, recordings and pages to review. Put a running app's address in the text.
- Run `panel.sh outcome "<one sentence>"` only before you end a turn that put something there to review, because it notifies the user.

## The reply

- Report in the reply, so that the user never needs the panel to know what happened, with the digest of [[skill:tldr-digest]] when that is on.
- Never write any other question in the reply, not even as a `❓ Question` section. End with how many wait in the panel, with the link that `panel.sh` printed, and how many you hold, with the titles of new ones only.
