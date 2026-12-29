---
name: setup-stack
description: Use when the user wants to set up chrisfls-stack, such as how agents reply and where they ask their questions, or to change those choices.
disable-model-invocation: true
---

# Set up the stack

Guide the user through what is optional, and set up only what they choose. What needs no choice already works.

The scripts below are in `<this skill's folder>/../../scripts/`. Their headers describe each command.

## How to guide

- First run `setup-instructions.sh status`, `setup-instructions.sh questions` and `setup-panel.sh status`, and open with what is set up now.
- Ask one question at a time, with your built-in tool for questions if you have one, in the user's language. Skip each question that the user already answered, or that an earlier answer settles, and say nothing about a later question before its turn.
- For each option, say in a line what the user gets and what it costs. Name the default, and never push past it.

## The questions

1. Do they want the recommended settings, or to choose each one?
   - Recommended: a yes to every part that `questions` prints, and their questions in the chat. Name each part in a few words. Go on to "Write it", and leave a panel that is set up as it is.
   - Choose each one: ask the parts below, then where questions go, then their browser.
   - Nothing: agents work as they do without this. Offer to remove what an earlier run wrote.
2. When they choose each one, ask every part that `questions` prints, one by one and in its order, as a yes or a no. Say what its `Yes` and `No` lines say, and what is on now. Yes is recommended.
3. Then ask where they want to answer agents' questions: in the chat, the default, or in a panel beside it. Read `references/panel.md` before you ask.
4. Last, which browser is theirs, for a task that needs their own sign-ins. Read `references/browser.md` before you ask.

## Write it

The script writes the text, so that the same answers give every user the same text. Never write, reword or add to it yourself, not even when the user asks for other words: tell them to put their own rules outside its block, which stay as they are.

1. Run `setup-instructions.sh show recommended`, or `show <part>=yes|no...` with every answer.
2. End your turn with one message that holds its whole output as it is, the file of each app that `status` found, and the question whether to write it: into the file of the app you run in, into those of all the apps, or not at all. The other apps need this plugin too.
3. Only after the user has seen the text and said yes, run `setup-instructions.sh write <app>[,<app>...]` with the same answers. Choosing the settings, or naming an app, is not that yes, because the user has not seen what goes into their file.

When `status` says "old text", the plugin changed since. Offer to write the same answers again.

## Finish

Tell the user which files changed, that new conversations follow them, that they can turn a part off in one conversation by saying so, that they can name the browser they use when it is not the computer's default, and that running this command again changes or removes everything.
