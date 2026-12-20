## Purpose

What `brainstorm` gives the user to decide a design with.

## ADDED Requirements

### Requirement: Brainstorm offers options the user can compare

When `brainstorm` proposes approaches, it SHALL propose at least two, and ideally three or more. For each approach it SHALL say how well it fits the existing codebase, how simple it is and what it trades off. It SHALL list the approach it recommends first, weighing fit and simplicity, and SHALL say which way it weighed them when the two disagree. It SHALL propose fewer than two only when only one approach makes sense, and SHALL then say why the others do not fit.

#### Scenario: The problem has several solutions

- GIVEN the user asks `brainstorm` for a design and the problem allows several approaches
- WHEN `brainstorm` proposes approaches
- THEN it lists at least two, ideally three or more, each with its fit to the codebase, its simplicity and its trade-offs, with the one it recommends first

#### Scenario: The best fit is not the simplest

- GIVEN the approach that fits the codebase best is not the simplest
- WHEN `brainstorm` lists the approaches
- THEN it says which way it weighed fit against simplicity, and does not hide it

#### Scenario: Only one approach makes sense

- GIVEN the request or the codebase leaves one workable approach
- WHEN `brainstorm` reaches the approaches
- THEN it proposes that one and says why the others do not fit
