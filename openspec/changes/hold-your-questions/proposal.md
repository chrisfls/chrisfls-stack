# Hold questions, and ask them together with the harness's own tool

## Why

The maintainer reports two problems with `tldr-digest`:

- Agents ask one question after another in the middle of the chat, where each one interrupts the user and gets lost.
- The skill does two jobs, a digest at the end of a turn and the rules for questions. Changing how agents ask puts the digest at risk, and an agent reads both to do either.

The harness's own question tool, which keeps a question on screen until the user answers, is named only in the `panel` skill, so a user without a panel never gets it.

## What changes

- **`tldr-digest`** keeps the digest alone.
- **`hold-your-questions`**, a new hidden skill, takes the questions. The agent settles what it can, holds the rest while any work can go on, and then asks everything at once with the harness's own question tool. While it waits, or when the user closes the tool without an answer, the reply names the questions by title only.
- **Harnesses without such a tool** keep the present rules, a lone question in the reply and otherwise the questions file, in the new skill's references.
- **`chrisfls-mode`** turns both on. With the mode off nothing changes: in a test, agents without any of these skills already asked two open questions together with the question tool.
- **The panel stays optional.** In a project that has one, the `panel` skill replaces both skills, and the session's line and `chrisfls-mode` now say so, because agents read them for nothing.

## Impact

- A question about one part of the work now waits until the other parts end. The user sees its title meanwhile, and can ask for it.
- A project with a panel starts with about 30 tokens more.
- To undo it, revert the merge commit.
- Left for a second change: a setup command that lets each user choose between these rules and the panel, with their own relay or none.

## Provisional names

- `hold-your-questions`: the skill, this change folder and its branch.
