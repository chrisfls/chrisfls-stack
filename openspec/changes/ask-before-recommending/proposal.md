# Ask the question that decides a recommendation before recommending

## Why

The maintainer asked for an evidence-based choice between three programming languages for a game. A research agent reported that the target platforms split the candidates, that the maintainer had not said which ones matter, and that they should rank them first. The lead agent never passed the question on. It recommended a language, and the platforms came up two weeks later, when they decided the choice after all.

Replayed on Haiku, agents recommended a language first, and asked about platforms beside it or not at all.

`continue-if-safe` told agents to do all work that does not depend on the answer, then ask once. Nothing said that a recommendation can depend on the answer, or that a subagent's report can hold such a question as a finding.

## What changes

- `continue-if-safe` has the agent ask a question whose answer could change its recommendation instead of recommending. It names no favorite, not even a provisional one, and marks no option as recommended. It also looks for such questions in subagents' reports.
- The rule is in `continue-if-safe`, not in `save-your-questions`, because `panel` replaces `save-your-questions` in a project with a panel.
- To make room, seven other lines of `continue-if-safe` are shorter, with the same rules.

## Impact

- One skill, and one requirement of `open-questions`.
- An agent that needs such an answer now stops for it, where it used to give a recommendation at once.
