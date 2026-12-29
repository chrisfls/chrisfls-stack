# Do not show a point nobody checked as a tie

## Why

The maintainer asked for an evidence-based choice between three programming languages for a game. The comparison had one cell for consoles across all three, "Not tested in any language". It was true, but it read as a tie, so consoles looked irrelevant to the choice. The languages do differ there: one of them can write its output as C, which console toolchains are built around. The maintainer found that two weeks after the decision, and the agent then tested it in minutes.

`straight-answers` told agents to mark what they did not check. The agent had done that, and the comparison still misled.

Replayed on Haiku, agents filled the row with three times "Not tested", never looked for a difference, and wrote that consoles did not separate the languages.

## What changes

- `straight-answers` says that in a comparison a point nobody checked is open, not a tie. The agent looks up what could set the options apart on it before it replies, and says for each option what it found.
- To make room, three other lines of `straight-answers` are shorter, with the same rules.

## Impact

- One skill, and one requirement of `claims`.
- A comparison with an unchecked point takes a web search or a look at the code more than before.
- The skill's persistent tests may now search the web, which the new one needs.
