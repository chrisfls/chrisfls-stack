# Use one panel from several computers

## Why

[#151](https://github.com/chrisfls/chrisfls-stack/pull/151) runs each panel on the Mac where the agents run. Agents on another computer have no panel, or one more to watch. One panel can gather the questions from every computer.

## What changes

- **The panel:** nothing. It runs on a Mac as `setup-panel.sh install` sets it up, with an address, and needs no container. A Plannotator Inbox that someone runs in another way works too.
- **Other computers:** `setup-panel.sh connect <name>@<url>` makes a key for the computer and keeps it there. `panel.sh` then works as before, and sends files as data instead of paths.
- **Answers:** a small job on each connected computer asks the panel every few seconds, and puts each reply into the T3 Code or Amp thread that waits for it. The panel's computer never gets a way into the others.

## Impact

- Builds on `ask-in-a-panel`.
- `connect` works on macOS and Linux. Agents on Windows keep the questions file for now.
- Only agents in T3 Code and Amp wake by themselves. Others read the answer with `panel.sh open`.
- Cloud machines, such as Amp orbs, reach only a panel on a Mac that made a key for them, not one that the Mac connects to.
- Whoever reaches the panel's address can read and answer, and can make a key. It belongs on a private network.
- To undo it: `setup-panel.sh remove <name>` on each connected computer, then revert the merge commit.
