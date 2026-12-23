## MODIFIED Requirements

### Requirement: No question about a choice already made

The `tldr-digest` skill SHALL have the agent drop each option that goes against what the user said, a rule, a doc or the project's design before it asks the user to choose. When one option is left, or the agent's reason to recommend one would be one of those, the agent SHALL take that option, say so in one line, and ask no question about it. The reason the agent gives for its recommendation SHALL say what goes wrong with the other option, and for whom, and what the recommended one costs. The skill's example SHALL show a question that nothing settles.

#### Scenario: The user's design covers the case

- GIVEN chrisfls mode is on
- AND the user says that a companion carrying an item back can join a fight before it delivers the item, and that dropping the item when a fight starts is wrong
- WHEN the agent writes down the companion's states and asks about what the design leaves open
- THEN the companion keeps the item through a fight, and no option the agent recommends rests on what the user said or designed

#### Scenario: A choice that needs the user

- GIVEN chrisfls mode is on
- AND neither the user, the docs nor the design says whether two old clients must keep working
- WHEN a change would break them
- THEN the agent asks, with its recommendation and the trade-off behind it
