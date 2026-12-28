# Hold questions, and ask them together with the harness's own tool

## Why

The maintainer reports these problems with `tldr-digest`:

- Agents ask one question after another in the middle of the chat, where each one interrupts the user and gets lost.
- Each earlier fix caused the next problem. Questions lacked context, then had too much. An update moved them from the question tool to the chat, where subagents' reports buried them. Repeating them each turn became spam. A panel stopped that, but the user has to open it all the time, even with nothing running.
- The skill does two jobs, a digest at the end of a turn and the rules for questions. Changing how agents ask puts the digest at risk, and an agent reads both to do either.

The harness's own question tool, which keeps a question on screen until the user answers, is named only in the `panel` skill, so a user without a panel never gets it.

## What changes

- **`tldr-digest`** keeps the digest alone.
- **`hold-your-questions`**, a new hidden skill, takes the questions. The agent settles what it can, holds the rest while any work can go on, and then asks everything at once with the harness's own question tool. While it waits, or when the user closes the tool without an answer, the reply says how many there are, with the titles of new ones only. Each question opens with one plain sentence, then its context.
- **Harnesses without such a tool** keep the present rules, a lone question in the reply and otherwise the questions file, in the new skill's references.
- **`chrisfls-mode`** turns both on. With the mode off nothing changes: in a test, agents without any of these skills already asked two open questions together with the question tool.
- **The panel stays optional**, and takes only the questions that do not block the agent. One that does is asked in the chat, with the question tool, as before. `panel` now replaces only `hold-your-questions`: the digest is back in the reply, and the panel notifies only when it holds something to review. The session's line and `chrisfls-mode` say so.

## Impact

- A question about one part of the work now waits until the other parts end. The user sees its title meanwhile, and can ask for it.
- A project with a panel starts with about 20 tokens more.
- To undo it, revert the merge commit.
- Left for a second change: a setup command that lets each user choose between these rules and the panel, with their own relay or none.

## Provisional names

- `hold-your-questions`: the skill, this change folder and its branch.
