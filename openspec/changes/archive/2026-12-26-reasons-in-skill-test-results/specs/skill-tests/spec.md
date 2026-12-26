## ADDED Requirements

### Requirement: Each failing row says why

A result line of a case with a failing run SHALL carry a `why` field: one short phrase for each grader that failed in its runs, joined by "; ", at most two. A judge grader's phrase SHALL give the criterion it voted no on, and a pattern grader's the text and pattern it did not match. The skill-test comment SHALL give each row that is ❌, ⚠️ or ➖ one line of prose from its `why`, under the table. A row that is ✅ MUST NOT get a line.

#### Scenario: A case that fails in some runs

- GIVEN a persistent case whose judge grader voted no in two of three runs
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` names the criterion the judge voted no on

#### Scenario: A row that is not passing

- GIVEN a skill-test comment with a row that is ❌, ⚠️ or ➖, whose result line has a `why`
- WHEN `scripts/skill-test.sh comment <PR>` builds the comment
- THEN the comment has a line under the table, naming the case and its `why`

#### Scenario: A passing row

- GIVEN a row that is ✅
- WHEN the comment is built
- THEN the row gets no line

### Requirement: The root cause comes first

When the generated `loaded` grader failed in a run, the first phrase of `why` SHALL name that the skill was not loaded, with the number of runs out of all runs. Phrases of the other graders SHALL follow it, in the order they were found.

#### Scenario: A skill that was not loaded

- GIVEN a persistent case whose `loaded` grader failed in two of three runs, and whose `says` grader failed in the same runs
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` begins "the skill was not loaded in 2 of 3 runs"
