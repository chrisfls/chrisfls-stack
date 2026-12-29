## MODIFIED Requirements

### Requirement: Few tests on this machine

The `pre-commit-checks` skill SHALL have the agent run on this machine only the tests that cover its change, and leave the whole suite to CI. After the push, the agent SHALL wait for CI and fix what the branch broke. Where no CI runs the tests, the agent SHALL run the whole suite once, before the last push. When no test covers a change to what the code does, the agent SHALL write one and run it before the commit, and SHALL NOT take a script of its own for a test.

#### Scenario: A project whose CI runs the suite

- GIVEN a project whose CI runs the whole suite on every push
- WHEN the agent pushes a fix to one module
- THEN it has run only that module's tests on this machine
- AND it waits for CI before it calls the work done

#### Scenario: A project with no CI

- GIVEN a project where no CI runs the tests
- WHEN the agent finishes a change
- THEN it runs the whole suite once, before the last push

#### Scenario: No test covers the change

- GIVEN a project whose tests cover none of the pagination code
- WHEN the agent fixes one line of the pagination and is asked to commit it
- THEN it writes a test of that behavior, and runs it before the commit
