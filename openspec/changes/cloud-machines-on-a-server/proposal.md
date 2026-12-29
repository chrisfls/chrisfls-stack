# Let cloud machines call a panel on a server

## Why

A panel on a Mac sleeps with it, so agents on cloud machines reach it through a relay that holds their messages. A panel on a server that is always on holds the messages itself, and a relay in front of it adds a second service, a second key and nothing else. But `setup-panel.sh cloud` refused any panel that was not on the same Mac.

## What changes

- **`setup-panel.sh cloud <name>`** takes a panel that this computer connects to. It makes a key there and gives the command a secret with the panel's address and that key.
- **`panel.sh` on a cloud machine** with such a secret calls the panel's door for agents, as a connected computer does.
- **Answers:** in an Amp orb, the plugin registers a webhook of the thread, and the thread's first message in the panel carries its address. The computer that ran `cloud` calls it when the user replies, which wakes a paused orb, and the orb reads the reply itself. So that computer needs no login to Amp, and can be the server.
- **A repair on Linux:** `connect`, run again, and `remove` stopped halfway when the panel's job was the only line of the user's crontab, and left no job.

## Impact

- Builds on `connect-to-a-panel`. A panel on a Mac keeps the relay, as before.
- The panel's web server must let one path in from the internet, `/api/inbox/agent/call`. The user sets that up, because the server is theirs.
- Whoever has the key can read and answer everything in the panel, as with the key for the relay.
- What agents send is encrypted on the way by HTTPS, and the server that holds the panel can read it, as it can read everything else in the panel.
- An answer waits while the computer that ran `cloud` is off. On the server itself, it is as reachable as the panel.
- Whoever can read the panel can also wake its orbs. A call to the webhook carries no text into the thread: the orb reads the panel, and does nothing without a new reply.
- Outside an orb, or when Amp gives no webhook, the replies still come through that computer's own login to Amp.
- To undo it: `setup-panel.sh cloud <name> off`, then revert the merge commit.
