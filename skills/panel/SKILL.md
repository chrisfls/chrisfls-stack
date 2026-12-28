---
name: panel
description: Use when you have a question for the user, or results, pictures or recordings for them to review, on a machine with a panel beside the chat.
disable-model-invocation: true
user-invocable: false
disable-slash-command: true
---

# Panel

The panel is a window beside the chat, where the user answers questions and reviews results while you work. Run its command, `<this skill's folder>/../../scripts/panel.sh`, called `panel.sh` below.

While you use the panel, skip [[skill:hold-your-questions]], even when a mode turns it on. When `panel.sh` exits with 3, or you can't run commands, there is no panel: follow that skill instead.

## Questions

- **Approval of a step that can't be undone or that other people see:** never in the panel, where any program on the computer can answer. Use your built-in tool for questions, or else end your last reply with it, under `### ⚠️ Your approval: <the step>`.
- **Nothing else can go on without the answer:** ask with the built-in tool. It always comes before the panel here. Only without one, ask in the panel and end your turn.
- **Other work can go on**, such as a subagent, a command or another step: ask in the panel as soon as the question comes up, even with a built-in tool, because it would stop that work. Then go on.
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
- Run `panel.sh outcome "<one sentence>"` only before you end a turn that put something there to review, because it notifies the user, who reads the rest in the reply.

## The reply

- Report in the reply, so that the user never needs the panel to know what happened, with the digest of [[skill:tldr-digest]] when that is on.
- Never write any other question in the reply, not even as a `❓ Question` section. Ask it first, as above, then end with how many questions wait in the panel, and the link that `panel.sh` printed.
