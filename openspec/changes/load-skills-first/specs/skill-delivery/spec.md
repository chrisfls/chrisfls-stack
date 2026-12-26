## ADDED Requirements

### Requirement: Skills come before files

`session-context.md` SHALL have the agent load the listed skills that fit in its first tool call, even when the request names the files to open.

#### Scenario: A request that names a file

- WHEN the user asks to change a page, and names it
- THEN the agent loads the skills that fit before it opens the page

## MODIFIED Requirements

### Requirement: Index skills point to hidden skills

An index skill SHALL list the hidden skills that join it, with when to load each, so that hidden skills cost no context until their situation comes up. Its listed description SHALL be built from each member's short index trigger, when the member gives one, so that it stays short and in step with its members. Its text SHALL say that it is only an index, and have the agent read, before its next step, each member that fits and not only the first.

#### Scenario: A skill joins an index

- GIVEN a hidden skill with `metadata.index` set to an index skill
- WHEN `scripts/skill-index.sh` runs
- THEN the index skill lists it with its description

#### Scenario: A member gives a short trigger

- GIVEN a skill that joins an index with `index-trigger: when a test fails or code misbehaves` under `metadata:`, or a vendored skill with that trigger in the fourth column of `vendor/index.tsv`
- WHEN `scripts/skill-index.sh` runs
- THEN the index skill's description holds "a test fails or code misbehaves" for it, and its own description stays as it was

#### Scenario: Two members fit

- GIVEN a test that fails now and then, and two raises of its wait that did not help
- WHEN the user asks whether to raise the wait once more
- THEN the agent reads both `no-guesswork` and `stop-digging`
