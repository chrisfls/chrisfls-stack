## ADDED Requirements

### Requirement: check-sync checks the skill tests of the whole branch

On a branch other than the default branch, `scripts/check-sync.sh` SHALL give `scripts/skill-test.sh check` every commit of the branch since its merge base with origin's default branch, pushed or not, including on a branch with no upstream. On the default branch it SHALL give it only the commits not yet pushed. It SHALL check each repository against its own origin's default branch.

#### Scenario: A skill change already pushed on a branch

- GIVEN a branch other than the default branch, whose pushed commit changes a skill, with no trailer and no passing change test
- WHEN `scripts/check-sync.sh` runs
- THEN it reports the skill and fails

#### Scenario: A branch with no upstream

- GIVEN a new branch with no upstream, whose commit changes a skill without a test
- WHEN `scripts/check-sync.sh` runs
- THEN it reports the missing upstream and the skill

#### Scenario: A pushed change on the default branch

- GIVEN the default branch, whose pushed commits changed a skill
- WHEN `scripts/check-sync.sh` runs with nothing unpushed
- THEN it does not report the skill

#### Scenario: A default branch named main

- GIVEN a repository whose origin's default branch is `main`
- WHEN `scripts/check-sync.sh` runs on a feature branch
- THEN it checks the branch's commits since `origin/main`
