## MODIFIED Requirements

### Requirement: Picks map to every provider by position

`right-size-agents` SHALL name its picks by Anthropic's models, Haiku, Sonnet, Opus and Fable, and SHALL list each supported provider's model families in the same order, fastest first. On another provider, the agent MUST take the newest model of the family in the same place, at the thinking picked for other models.

#### Scenario: Codex

- GIVEN an agent in Codex, on OpenAI's models
- WHEN the ladder for other models picks Opus at low thinking for a subagent
- THEN it picks a Sol model at low reasoning effort

## ADDED Requirements

### Requirement: Other models have a list of picks of their own

`right-size-agents` SHALL name the versions of Sonnet and Opus that the picks in `SKILL.md` need. It SHALL keep the picks for other providers' models, and for older Anthropic ones, in `references/other-models.md`. A change to one list MUST NOT change the other unasked.

#### Scenario: A harness that has no Sonnet 5.6

- GIVEN an agent whose harness starts Sonnet 5.5 and Opus 5.5 at most
- WHEN it sizes a subagent that writes ordinary new code
- THEN it picks Opus 5.5 at medium thinking, as `references/other-models.md` says

### Requirement: Each family has its own kind of job

On the versions that its picks were set for, `right-size-agents` SHALL pick Haiku for rote or narrow work, Sonnet for all other development work that is not critical, and Opus for planning, design, new ideas and anything critical. It MUST NOT pick Fable, unless the user names it or wants ideas where originality matters most and a wrong one costs little.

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
