---
name: panel
description: Use when you have a question for the user, or results, pictures or recordings for them to review, on a machine with a panel beside the chat.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
---

# Panel

The panel is a window beside the chat, where the user answers questions and reviews results while you work. Run its command, `<this skill's folder>/../../scripts/panel.sh`, called `panel.sh` below.

While you use the panel, skip [[skill:tldr-digest]], even when a mode turns it on. When `panel.sh` exits with 3, or you can't run commands, there is no panel: follow only that skill.

## Questions

- When nothing else can go on without the answer, ask with your built-in tool for questions. It always comes before the panel here. Only without such a tool, ask in the panel and end your turn.
- While other work can go on, such as a subagent, a command or another step, ask in the panel as soon as the question comes up, even with such a tool, because it would stop that work. Then go on.
- Never ask in the panel for approval of a step that can't be undone or that other people see, because any program on the computer can answer there. Use the built-in tool, or else end the reply with it, under `### ⚠️ Your approval: <the step>`.
- Leave a question that is still open when the other work ends in the panel. Never ask it a second time, in any words.
- A subagent reports its question to you, and you ask it.

Pipe the question into `panel.sh ask <short-name>`:

```markdown
<The question>

<What you found, why nobody but the user can decide it, and what the answer changes>

Holds up: <the work that waits for it>

- [ ] <Choice> — <what the user gains and loses>
- [ ] <Choice> — <what the user gains and loses>

Recommended: <Choice>
```

- Give each choice its picture when the user would see the difference: `- [ ] <Choice> — ![<Choice>](/absolute/path.png) <what changes>`.
- An answer comes in as a message, but only once your turn ends. Run `panel.sh open`, which lists the answers, before you start work that a question holds up, and before you end a turn.

## Results

- Run `panel.sh request "<what the user asked, in a few words>"` after each message that the user wrote. A subagent's report is not one.
- Run `panel.sh did changed|found|failed|next "<one result>"` for each result as it comes, with `file:line` for code.
- Run `panel.sh show "<what to look at>" <file>...` for screenshots, recordings and pages to review. Put the address of a running app in the text.
- Run `panel.sh outcome "<one sentence>"` before you end a turn that had several results.

## The reply

- Answer the user first, in a few lines, and leave the list of results to the panel, with no TL;DR.
- Never write any other question in the reply, not even as a `❓ Question` section. Ask it first, as above, then end with how many questions wait in the panel, and the link that `panel.sh` printed.
