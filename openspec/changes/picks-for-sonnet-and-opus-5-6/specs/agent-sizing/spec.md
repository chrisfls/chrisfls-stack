## ADDED Requirements

### Requirement: Each family has its own kind of job

`right-size-agents` SHALL pick Haiku for rote or narrow work, Sonnet for all other development work that is not critical, and Opus for planning, design, new ideas and anything critical. It MUST NOT pick Fable, unless the user names it or wants ideas where originality matters most and a wrong one costs little.

#### Scenario: Demanding new code

- GIVEN a user who wants a subagent to write a new module that must agree with six others
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at extra high thinking, and not Opus or Fable

#### Scenario: A critical code change

- GIVEN a code change where a mistake would irreversibly harm people
- WHEN the agent picks the subagent's model
- THEN it picks Opus at high thinking or more

#### Scenario: Planning with no requirements

- GIVEN a user who wants a subagent to plan a change that has no requirements yet
- WHEN the agent picks the subagent's model
- THEN it picks Opus at extra high thinking, and not Fable

#### Scenario: Originality above all

- GIVEN a user who wants ideas nobody would expect, and cares less whether each is right
- WHEN the agent picks the subagent's model
- THEN it picks Fable at low thinking

### Requirement: A pick rests on measured results

A change to a pick of `right-size-agents` SHALL state, in its design, results of the old and the new pick at their thinking levels, from benchmarks or trials of the kind of job. The persistent cases of the skill MUST NOT count as such results, because they test only whether an agent picks what the skill says. A change MUST NOT lower the thinking a job gets. A new pick MUST NOT score lower than the old one, or cost more for the same results, without a reason in the design.

#### Scenario: A new Sonnet does what an old Opus did

- GIVEN a new Sonnet that at high thinking scores higher than the old Opus did at low
- WHEN an agent changes a pick from Opus low to the new Sonnet
- THEN it picks Sonnet at low thinking or more, and the design shows both scores
