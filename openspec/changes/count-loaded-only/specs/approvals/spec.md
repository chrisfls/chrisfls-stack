## ADDED Requirements

### Requirement: Computed conflicts are no question

The `check-dont-ask` skill SHALL tell the agent to settle a conflict on a value that a script computes by rerunning the script on the merged files, and to neither ask about nor list for others such a conflict that only a later merge would bring.

#### Scenario: Two open pull requests on one computed line

- GIVEN two open pull requests that each change a count that a script computes
- WHEN the agent reports on them
- THEN it asks the user for nothing about the count, and names no step for whoever merges
