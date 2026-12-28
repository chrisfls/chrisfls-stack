## ADDED Requirements

### Requirement: Reopen a choice once its reason is gone

When the agent's own work ends a limit that it named earlier, the `straight-answers` skill SHALL make its reply say what the user chose because of that limit, and what the agent would choose now.

#### Scenario: A bridge that ends "it must run here"

- GIVEN the agent said that a page must run on the user's laptop, and the user put it there instead of on a server
- WHEN the agent builds what lets the page serve agents on any machine, and reports it
- THEN the reply says that the page no longer has to run on the laptop, and which place the agent would choose now
