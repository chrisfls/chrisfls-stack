## ADDED Requirements

### Requirement: The check needs a fix test's copy

`scripts/skill-test.sh check` SHALL report each change test of kind fix that its range adds when the same range leaves `evals/<skill>.md` without a copy of it. A copy SHALL be a case with the same prompt, whitespace aside: a `## behavior:` case, a `## trigger` case for a test that checks only that the skill loads, or a `## skip` case for a test with `expect: skip`. The check SHALL NOT report a fix test that landed before its range.

#### Scenario: A fix with its copy

- GIVEN a branch that adds a fix test, and a `## behavior:` case with the same prompt in `evals/<skill>.md`
- WHEN `scripts/skill-test.sh check` runs on it
- THEN it reports nothing about the copy

#### Scenario: A fix without its copy

- GIVEN a branch that adds a fix test, and no case with its prompt in `evals/<skill>.md`
- WHEN `scripts/skill-test.sh check` runs on it
- THEN it names the test and says to copy it into `evals/<skill>.md` in the pull request or commit that lands the fix
- AND it exits 1

#### Scenario: An older fix test

- GIVEN a fix test on the default branch with no copy
- WHEN `scripts/skill-test.sh check` runs on a branch that does not add it
- THEN it reports nothing about that test
