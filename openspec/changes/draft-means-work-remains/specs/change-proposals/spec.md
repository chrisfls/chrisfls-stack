## RENAMED Requirements

- FROM: `### Requirement: Draft until decided and tested`
- TO: `### Requirement: Draft until tested`

## MODIFIED Requirements

### Requirement: Draft until tested

A pull request SHALL open as a draft once its change has a first commit, and each commit SHALL be pushed as soon as it is made. It SHALL be marked ready as soon as its tests have run, with each failure fixed or posted as a decision, even while decisions are pending, because the maintainer reviews only pull requests marked ready. It SHALL be marked draft again as soon as a change needs a test rerun or a page update.

#### Scenario: The first commit of a change

- GIVEN a change with its first commit
- WHEN the author pushes it
- THEN the author opens its pull request as a draft

#### Scenario: Decisions made and tests run

- GIVEN a draft pull request whose decisions the maintainer made in comments
- WHEN the author has applied them, and the tests have run and pass
- THEN the author marks it ready

#### Scenario: Tests run with a decision pending

- GIVEN a draft pull request that lists a pending decision
- WHEN its tests have run and pass
- THEN the author marks it ready, and the decision stays listed for the maintainer

#### Scenario: A change needs a new decision

- GIVEN a pull request marked ready
- WHEN a change raises a new decision
- THEN the author lists it under Pending decisions, and the pull request stays ready

#### Scenario: A change needs a test rerun

- GIVEN a pull request marked ready
- WHEN a change needs a test rerun or a page update
- THEN the author marks it draft again until that is done

### Requirement: Open decisions go to the maintainer

The author SHALL list under Pending decisions in the pull request body each choice that waits on the maintainer, with its options and what each changes, and link the lines it needs read in the diff. It MUST NOT list a request to approve the change, which the review does. Meanwhile the author SHALL go on with the option it recommends. The maintainer decides in a comment, and the author then applies the decision and removes it from the list.

#### Scenario: The author is unsure between two ways

- GIVEN a change that can be done in two ways
- WHEN the author cannot tell which the maintainer wants
- THEN the author goes on with the one it recommends, and lists both under Pending decisions, with a link to the lines they concern
- AND the pull request is marked ready once its tests have run

#### Scenario: The maintainer wants to approve the text

- GIVEN a change whose author is sure of each choice, and a maintainer who asked to approve its text
- WHEN the author fills in the body
- THEN Pending decisions says "None", and the maintainer approves the text by reviewing the pull request

#### Scenario: The maintainer decides

- GIVEN a decision listed under Pending decisions
- WHEN the maintainer decides it in a comment
- THEN the author applies the decision and removes it from the list
