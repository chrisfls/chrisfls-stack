## Purpose

What `brainstorm` gives the user to decide a design with.

## ADDED Requirements

### Requirement: Brainstorm offers options the user can compare

When `brainstorm` proposes approaches, it SHALL propose at least three when the problem allows, two only when only two make sense, and more when they help. For each approach it SHALL say how well it fits the existing codebase, how simple it is and what it trades off. It SHALL list the approach it recommends first, weighing fit and simplicity, and SHALL say which way it weighed them when the two disagree. When only one approach makes sense, it SHALL say why the others do not fit.

#### Scenario: The problem has several solutions

- GIVEN the user asks `brainstorm` for a design and the problem allows several approaches
- WHEN `brainstorm` proposes approaches
- THEN it lists at least three, each with its fit to the codebase, its simplicity and its trade-offs, with the one it recommends first

#### Scenario: The best fit is not the simplest

- GIVEN the approach that fits the codebase best is not the simplest
- WHEN `brainstorm` lists the approaches
- THEN it says which way it weighed fit against simplicity, and does not hide it

#### Scenario: Only one approach makes sense

- GIVEN the request or the codebase leaves one workable approach
- WHEN `brainstorm` reaches the approaches
- THEN it proposes that one and says why the others do not fit
