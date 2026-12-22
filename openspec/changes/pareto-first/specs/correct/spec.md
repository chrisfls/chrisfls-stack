## ADDED Requirements

### Requirement: Sharpen before adding or enforcing

For a mistake that agents repeat, the `correct` skill SHALL have the agent remove the cause first, then sharpen the rule that covers the mistake or get it to the agent at the right moment, then write a new rule only when none covers it. It SHALL allow a permission or a script that blocks the mistake only when the mistake does harm that no later step undoes, and SHALL NOT propose a hook that reminds the agent.

#### Scenario: A rule that loaded and did not hold

- GIVEN a rule that the agent read before it made the mistake, and a mistake that is easy to undo
- WHEN the agent runs the `correct` skill
- THEN it proposes to make that rule clearer, move it or shorten the skill around it
- AND it proposes no hook or script
