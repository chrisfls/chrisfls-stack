# Send a question left in the chat back, without a panel too

## Why

Agents still end a reply with a question after they were told where questions go. The user reads past it, and the next reply buries it. `save-your-questions` covers the case and was not followed, so more wording does not help. A check on the last message does: with a panel, a Stop hook already sends the agent back once. Without one, nothing did.

## What changes

- **`scripts/question-in-chat.sh`**, named `question-to-panel.sh` before, also works without a panel. It sends the agent back once, to ask with the app's own question tool, or to hold the question while other work goes on.
- **It stays silent where it would do harm:** when the user did not turn `save-your-questions` on, when the agent has no question tool, and in a run that no user watches, where the question would be lost.
- **Antigravity and OpenCode** run the check too, which only Claude Code, Codex and Amp did. Amp has no question tool, so there it still needs a panel.
- **The note of Keep going** leaves where to ask to these rules, not only to the panel's.

## Impact

- It asks no model and adds nothing to a session until it finds a question. A reply it sends back costs one more answer.
- A user who says no to Questions in `setup-stack`, or never ran it, sees no change.
- Codex asks the user to trust the hooks again, because the plugin changed.
- It builds on the change `recommended-settings`, whose text tells whether the user turned the rules on.
