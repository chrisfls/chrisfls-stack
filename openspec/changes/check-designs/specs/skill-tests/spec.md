## ADDED Requirements

### Requirement: A test reaches the web only when it asks to

A skill test SHALL run without web access, unless its `tools` list WebSearch or WebFetch.

#### Scenario: A test of a search

- GIVEN a test whose `tools` list WebSearch
- WHEN `skill-test.sh run` runs it
- THEN the agent can search the web

#### Scenario: Any other test

- GIVEN a call in which no test lists a web tool
- WHEN `skill-test.sh run` runs it
- THEN no web tool is available
