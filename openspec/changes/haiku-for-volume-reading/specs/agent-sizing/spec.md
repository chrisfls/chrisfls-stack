## MODIFIED Requirements

### Requirement: Haiku checks and Sonnet changes code

`right-size-agents` SHALL pick Haiku for finding, collecting and checking, and for simple or everyday analysis in volume that changes nothing. It SHALL pick Sonnet for changing code, in volume too, for simple new code, for other everyday reviews and analysis, and for researching a job to rate it.

#### Scenario: A simple edit

- GIVEN a user who wants a subagent to rename a flag in one file
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at low thinking, and not Haiku

#### Scenario: An edit across many places

- GIVEN a user who wants a subagent to change code in five places that must agree
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at high thinking

#### Scenario: Simple new code

- GIVEN a user who wants a subagent to write a small new script, and says exactly what it does
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at high thinking, and not Opus

#### Scenario: Analysis in volume

- GIVEN a user who wants subagents to work out the cause of each of 3,000 support tickets, and to change nothing
- WHEN the agent picks the subagents' model
- THEN it picks Haiku at extra high thinking
- AND it gives each subagent at most 100,000 tokens to read

#### Scenario: Edits in volume

- GIVEN a user who wants a subagent to make 600 everyday edits that each stand alone
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at low thinking, and not Haiku

#### Scenario: Simple edits in volume

- GIVEN a user who wants a subagent to make the same mechanical edit in 2,000 files
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at low thinking, and not Haiku

#### Scenario: A job nobody has rated

- GIVEN a user in no hurry who cannot tell how hard a job is
- WHEN the agent starts a subagent to research the job and rate it
- THEN it picks Sonnet at low thinking, or Hydrogen at high on Google's models
