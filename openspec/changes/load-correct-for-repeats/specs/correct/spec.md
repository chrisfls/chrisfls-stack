## ADDED Requirements

### Requirement: Loads for a repeated mistake

The description of the `correct` skill SHALL name a user who says that agents keep making a mistake, besides one who corrects a mistake, so that the skill loads when the mistake is in a project's code too.

#### Scenario: The mistake is in the code

- GIVEN a user who says that an agent called `open()` for the fourth time instead of the project's wrapper, and asks why this keeps happening
- WHEN the agent chooses which skills to load
- THEN it loads `correct`
