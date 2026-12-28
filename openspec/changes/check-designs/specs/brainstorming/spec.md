## ADDED Requirements

### Requirement: Brainstorm checks its designs

`brainstorm` SHALL search for tools that already do the job before it proposes approaches, and offer adopting the best one as an approach. Before it describes the chosen design, it SHALL check it against the user's own words, and open with what it does not meet.

#### Scenario: A tool already does the job

- GIVEN `brainstorm` is about to propose approaches
- WHEN an existing tool does the job
- THEN adopting it is one of the approaches
