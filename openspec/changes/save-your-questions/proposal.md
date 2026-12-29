# Hold questions, and ask them together with the harness's own tool

## Why

The maintainer reports these problems with `tldr-digest`:

- Agents ask one question after another in the middle of the chat, where each one interrupts the user and gets lost.
- Each earlier fix caused the next problem. Questions lacked context, then had too much. An update moved them from the question tool to the chat, where subagents' reports buried them. Repeating them each turn became spam. A panel stopped that, but the user has to open it all the time, even with nothing running.
- Agents asked questions that the user could not follow, and after a side question asked a new one without the ones still open. A rule that repeated all of them in each reply was reverted, because it contradicted `tldr-digest`.
- The skill does two jobs, a digest at the end of a turn and the rules for questions. Changing how agents ask puts the digest at risk, and an agent reads both to do either.

The harness's own question tool, which keeps a question on screen until the user answers, is named only in the `panel` skill, so a user without a panel never gets it.

## What changes

- **`tldr-digest`** keeps the digest alone.
- **`save-your-questions`**, a new hidden skill, takes the questions. The agent settles what it can, holds the rest while any work can go on, and then asks everything at once with the harness's own question tool. While it waits, or when the user closes the tool without an answer, the reply says how many there are, with the titles of new ones only. Each question opens with one plain sentence, then its context.
- **Harnesses without such a tool** keep the present rules, a lone question in the reply and otherwise the questions file, in the new skill's references.
- **`chrisfls-mode`** turns both on. With the mode off nothing changes: in a test, agents without any of these skills already asked two open questions together with the question tool.
- **The panel stays optional**, and takes only the questions whose answer can change work under way while other work goes on, so that nobody builds the wrong thing and the question stops nothing. One about something later waits until the end, and one that blocks the agent is asked in the chat, with the question tool, as before. When the rest of the work ends with a question still open in the panel, the agent takes it out of there with the new `panel.sh withdraw` and asks it in the chat too, so that the user need not open the panel while nothing runs, and never has one question in two places. `panel.sh open` no longer reports a choice that the user picked and has not sent as the answer. `panel` now replaces only `save-your-questions`: the digest is back in the reply, and the panel notifies only when it holds something to review. The session's line and `chrisfls-mode` say so.

- **Open questions** stay open until answered. The next call of the tool holds the older ones beside the new ones, so none is lost and no reply repeats them. `straight-answers` no longer says to ask each question only once.

- **No work on a guess.** While a question is open, the agent puts off the work that its answer can change, and does the rest first, with or without a panel. Without one, it asks at once where the harness can ask without stopping the work, and at the end where it cannot.

## Not covered

- Nothing checks the last message without a panel: an agent that ignores the rules and leaves a question in the chat is not sent back. The Stop hook does that only in a project with a panel.

## Impact

- Without a panel, a question about one part of the work waits until the other parts end, and so does that part. The user sees its title meanwhile, and can ask for it.
- A project with a panel starts with about 20 tokens more.
- To undo it, revert the merge commit.
- Left for a second change: a setup command that lets each user choose between these rules and the panel, with their own relay or none.

## Provisional names

None
