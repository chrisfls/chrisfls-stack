# Use a panel that runs on a server

## Why

[#151](https://github.com/chrisfls/chrisfls-stack/pull/151) runs each panel on the computer where the agents run, so the panel is off when that computer is, and agents on another computer have a panel of their own. One on a server stays on, and gathers the questions from every computer.

## What changes

- **Server:** `panel-server/Dockerfile` builds an image of the panel, and `compose.yaml` beside it runs one container, for Docker Compose or a tool such as Dockge. It opens at one address only, and contacts nobody.
- **Computers with agents:** `setup-panel.sh connect <name>@<url>` makes a key for the computer and keeps it there. `panel.sh` then works as before, and sends files as data instead of paths.
- **Answers:** a small job on each computer asks the server every few seconds, and puts each reply into the T3 Code or Amp thread that waits for it. The server never gets a way into the computers.

## Impact

- Builds on `ask-in-a-panel`, and merges after it.
- `connect` works on macOS and Linux. Agents on Windows keep the questions file for now.
- Only agents in T3 Code and Amp wake by themselves. Others read the answer with `panel.sh open`.
- Cloud machines, such as Amp orbs, reach only a panel on a Mac for now, not one on a server.
- Whoever reaches the server's address can read and answer, and can make a key, as with a panel at a network address. It belongs on a private network.
- To undo it: `setup-panel.sh remove <name>` on each computer, `docker compose down` on the server, then revert the merge commit.
