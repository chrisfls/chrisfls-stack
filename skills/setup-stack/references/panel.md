# Where questions go

`setup-panel.sh status` says what is set up now.

Take each address, relay and pattern only from the user. Never offer one that you found in a file, a note or another plugin, because it may belong to someone else. Without one of their own, the user needs none. Mention relays only at the question about cloud machines, never to a user who keeps the chat.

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
5. Do they run agents on cloud machines, such as Amp orbs?
   - No, the default: the panel contacts no relay.
   - Yes, with a panel on another computer, at an address that starts with `https://`: no relay, `setup-panel.sh cloud <name> <command>...`. Its web server must let the internet reach `/api/inbox/agent/call` and nothing else. Run it on a computer that is always on, because that one wakes the machines.
   - Yes, with a panel on this Mac: they choose the relay. Always pass it, `setup-panel.sh cloud <name> --relay <address> <command>...`.
     - Their own, at an address they give.
     - The one of the panel's maker, `https://relay.plannotator.ai`: it can't read messages, but sees their times and sizes.

Then show the commands, and run them. Running them needs no second approval, because the user just chose each part. Run `setup-panel.sh status`, and tell the user the panel's address, and that `setup-panel.sh remove` undoes it.
