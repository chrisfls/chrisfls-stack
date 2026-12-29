# brainstorming Specification

## Purpose

What `brainstorm` gives the user to decide a design with.

## Requirements

### Requirement: Brainstorm offers as many approaches as the problem allows

When `brainstorm` proposes approaches, it SHALL offer as many as the problem allows, because more is better: up to about ten as a suggestion, not a limit. Three SHALL be enough, two acceptable, and one acceptable when only one makes sense, with why the others do not fit.

#### Scenario: The problem has several solutions

- GIVEN the user asks `brainstorm` for a design and the problem allows several approaches
- WHEN `brainstorm` proposes approaches
- THEN it lists three or more

#### Scenario: Only one or two approaches make sense

- GIVEN the request or the codebase leaves one or two workable approaches
- WHEN `brainstorm` reaches the approaches
- THEN it proposes those, and for a single one says why the others do not fit, without treating the brainstorm as failed

### Requirement: Brainstorm gives the context to choose between approaches

For each approach, `brainstorm` SHALL say how well it fits the existing codebase, how simple it is and what it trades off. It SHALL list the approach it recommends first, weighing fit and simplicity, and SHALL say which way it weighed them when the two disagree.

#### Scenario: The approaches are listed

- GIVEN `brainstorm` proposes several approaches
- WHEN it lists them
- THEN each one has its fit to the codebase, its simplicity and its trade-offs, with the one it recommends first

#### Scenario: The best fit is not the simplest

- GIVEN the approach that fits the codebase best is not the simplest
- WHEN `brainstorm` lists the approaches
- THEN it says which way it weighed fit against simplicity, and does not hide it

### Requirement: Brainstorm checks its designs

`brainstorm` SHALL search for tools that already do the job before it proposes approaches, and offer adopting the best one as an approach. Before it describes the chosen design, it SHALL check it against the user's own words, and open with what it does not meet.

#### Scenario: A tool already does the job

- GIVEN `brainstorm` is about to propose approaches
- WHEN an existing tool does the job
- THEN adopting it is one of the approaches

### Requirement: Brainstorm offers several blind designs

With its approaches, `brainstorm` SHALL offer `best-of 3 & combine`, in which several agents each make a whole design from the agreed requirements and the best parts are combined, and SHALL say what it costs. It SHALL leave the offer out of a small change, or one with a single right answer. It MUST NOT start the agents before the user takes the offer. The combined design SHALL go through the same review and approval as an approach that the user picks.

#### Scenario: The design is open

- GIVEN the requirements of a new page are agreed, and how it looks and works is open
- WHEN `brainstorm` proposes its approaches
- THEN it offers `best-of 3 & combine` beside them, with its cost, and starts nothing

#### Scenario: The user takes the offer

- GIVEN `brainstorm` offered `best-of 3 & combine`
- WHEN the user takes it
- THEN each agent's brief holds the agreed requirements and none of the approaches, and the user reviews the combined design in parts before approving it

#### Scenario: The change is small

- GIVEN the user asks `brainstorm` about one new option of a command
- WHEN it proposes how to do it
- THEN it makes no such offer
