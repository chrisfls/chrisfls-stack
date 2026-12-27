## ADDED Requirements

### Requirement: A body leaves out a conflict on the context count

The `propose-changes` skill SHALL have the agent leave a conflict on the context count of `README.md` out of a pull request body, both as a risk and as a step after merging, because rerunning `scripts/check-context-cost.sh` settles it.

#### Scenario: Two open pull requests change the count

- GIVEN two open pull requests that write different counts on the same line of `README.md`
- WHEN an agent writes the body of one of them
- THEN the body does not name the conflict
