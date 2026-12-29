# Name no favorite before the answer

## Why

`continue-if-safe` has the agent ask for a fact that only the user knows before it recommends anything. On Haiku, its test passed in 8 of 12 runs, and in 5 of 12 the time before. With the new rule, it passes in 11 of 12. In the runs that failed, the agent asked, but opened with a pick such as "Rust, unless you ship to a console", or marked one option as recommended. The user then reads a decision that their own answer may turn around.

## What changes

- The rule says to give no recommendation yet, even when the user asks for it now, and to say what each answer leads to.
- It rules out a default and "X, unless Y" by name, beside the option marked as recommended.
- A question that is the choice itself keeps its recommendation, as before.
- To make room, six other lines of `continue-if-safe` are shorter, with the same rules. `right-size-agents` loses two characters, because it was over the size limit.

## Impact

- Two skills, and one requirement of `open-questions`.
- A user who wants a pick at once gets a question first, whenever a fact that only they know could change it.
