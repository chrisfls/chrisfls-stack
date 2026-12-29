---
name: setup-stack
description: Use when the user wants to set up the optional parts of chrisfls-stack, such as where agents ask their questions, or to change that choice.
disable-model-invocation: true
---

# Set up the stack

Guide the user through what is optional, and set up only what they choose. What needs no choice already works.

`setup-panel.sh` below is `<this skill's folder>/../../scripts/setup-panel.sh`. Its header describes each command.

## How to guide

- Run `setup-panel.sh status` first, and open with what is set up now.
- Ask one question at a time, with your built-in tool for questions if you have one. Skip each question that the user already answered, or that an earlier answer settles, and say nothing about a later question before its turn, such as relays to a user who keeps the chat.
- For each option, say in a line what the user gets and what it costs. Name the default, and never push past it.
- Take each address, relay and pattern only from the user. Never offer one that you found in a file, a note or another plugin, because it may belong to someone else. Without one of their own, the user needs none.

## The questions

1. Where do they want to answer agents' questions?
   - In the chat, the default: nothing to install. With a panel set up, offer `setup-panel.sh remove`, which keeps its data. Ask nothing more.
   - In a panel beside the chat, Plannotator Inbox: a question that does not stop the agent waits there while it works, and so do pictures and pages to review. One that stops it still comes in the chat. It is one more window to watch and program to run, and any program on the computer can answer in it.
2. Where does the panel run?
   - On this computer, only on a Mac: `setup-panel.sh install <name>`.
   - On another computer of theirs, from a Mac or Linux: `setup-panel.sh connect <name>@<URL>`, with the address they give. On Windows neither works yet, so say so, and keep the chat.
3. Which projects use it?
   - All, the default: no pattern.
   - Some, or work and personal matters apart: a panel each, `<name>=<pattern>`, with a pattern for the Git remotes the user names.
4. Only for a panel on this Mac: do they want to open it from other devices? No is the default. Yes needs a name of this Mac on a private network, `<name>@<address>`. The panel asks for no password there.
5. Only for a panel on this Mac: do they run agents on cloud machines, such as Amp orbs?
   - No, the default: the panel contacts no relay.
   - Yes: they choose the relay. Always pass it, `setup-panel.sh cloud <name> --relay <address> <command>...`.
     - Their own, at an address they give.
     - The one of the panel's maker, `https://relay.plannotator.ai`: it can't read messages, but sees their times and sizes.

## Finish

- Show the commands, then run them. Running them needs no second approval, because the user just chose each part.
- Run `setup-panel.sh status`, and tell the user the panel's address, that new sessions use it, and that `setup-panel.sh remove` undoes it.
