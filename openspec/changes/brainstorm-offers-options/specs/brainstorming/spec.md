## Purpose

What `brainstorm` gives the user to decide a design with.

## ADDED Requirements

### Requirement: Brainstorm offers options the user can compare

When `brainstorm` proposes approaches, it SHALL offer as many as the problem allows, because more is better: up to about ten as a suggestion, not a limit. Three SHALL be enough, two acceptable, and one acceptable when only one makes sense, with why the others do not fit. For each approach it SHALL say how well it fits the existing codebase, how simple it is and what it trades off. It SHALL list the approach it recommends first, weighing fit and simplicity, and SHALL say which way it weighed them when the two disagree.

#### Scenario: The problem has several solutions

- GIVEN the user asks `brainstorm` for a design and the problem allows several approaches
- WHEN `brainstorm` proposes approaches
- THEN it lists three or more, each with its fit to the codebase, its simplicity and its trade-offs, with the one it recommends first

#### Scenario: The best fit is not the simplest

- GIVEN the approach that fits the codebase best is not the simplest
- WHEN `brainstorm` lists the approaches
- THEN it says which way it weighed fit against simplicity, and does not hide it

#### Scenario: Only one or two approaches make sense

- GIVEN the request or the codebase leaves one or two workable approaches
- WHEN `brainstorm` reaches the approaches
- THEN it proposes those, and for a single one says why the others do not fit, without treating the brainstorm as failed
