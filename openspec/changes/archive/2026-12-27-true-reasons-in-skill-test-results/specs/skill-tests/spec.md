## MODIFIED Requirements

### Requirement: Each failing row says why

A result line of a case with a failing run SHALL carry a `why` field in prose: at most two reasons, joined by "; ", each with the number of runs it holds for out of all runs. A pattern check's reason SHALL say whether the text is missing, or is there but must not be. The skill-test comment SHALL give each row that is ❌, ⚠️ or ➖ one line of prose from its `why`, under the table. A row that is ✅ MUST NOT get a line.

#### Scenario: A case that fails in some runs

- GIVEN a persistent case whose judge grader voted no in two of three runs
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` names the criterion the judge voted no on, "in 2 of 3 runs"

#### Scenario: A reply that holds a forbidden phrase

- GIVEN a case with a `not says:` check, whose phrase is in the last message of one of three runs
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` says that the last message has text that it must not have, in 1 of 3 runs

#### Scenario: A row that is not passing

- GIVEN a skill-test comment with a row that is ❌, ⚠️ or ➖, whose result line has a `why`
- WHEN `scripts/skill-test.sh comment <PR>` builds the comment
- THEN the comment has a line under the table, naming the case and its `why`

#### Scenario: A passing row

- GIVEN a row that is ✅
- WHEN the comment is built
- THEN the row gets no line

### Requirement: The root cause comes first

When the generated `loaded` grader failed in a run, the first reason of `why` SHALL say so, with the number of runs out of all runs: that the skill was not loaded, or, in a case where it must not load, that it was. The other reasons SHALL follow it, from the most runs to the fewest.

#### Scenario: A skill that was not loaded

- GIVEN a persistent case whose `loaded` grader failed in two of three runs, and whose `says` grader failed in the same runs
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` begins "the skill was not loaded in 2 of 3 runs"

#### Scenario: A skill that should not load

- GIVEN a skip case whose skill loaded in one of three runs
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` says that the skill was loaded, but should not be, in 1 of 3 runs

## ADDED Requirements

### Requirement: A judge's vote with its reason

A judge's reason in `why` SHALL give the criterion it voted no on, and the judge's own reason where the result file keeps one. When it keeps none, for a run whose skill loaded as it should, `why` SHALL say that the root cause needs a read of a failing run's trace.

#### Scenario: A judge that gave no reason

- GIVEN a persistent case whose judge grader voted no in two of three runs, each with the skill loaded
- WHEN `scripts/skill-test.sh run` records its result line
- THEN the line's `why` names the criterion the judge voted no on, "in 2 of 3 runs"
- AND says that the root cause needs a read of a failing run's trace
