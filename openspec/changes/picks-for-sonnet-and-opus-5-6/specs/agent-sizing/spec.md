## ADDED Requirements

### Requirement: Haiku checks and Sonnet changes code

`right-size-agents` SHALL pick Haiku for finding, collecting and checking. It SHALL pick Sonnet for changing code, for simple new code, and for everyday reviews and analysis.

#### Scenario: A simple edit

- GIVEN a user who wants a subagent to rename a flag in one file
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at low thinking, and not Haiku

#### Scenario: An edit across many places

- GIVEN a user who wants a subagent to change code in five places that must agree
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at high thinking

#### Scenario: Simple new code

- GIVEN a user who wants a subagent to write a small new script, and says exactly what it does
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at high thinking, and not Opus

### Requirement: Opus writes new code and takes what needs insight or trust

`right-size-agents` SHALL pick Opus for new code that is not simple, and for work that needs more insight or trust: planning, design, new ideas, reviews that need judgment, a cause to trace across many places, and anything critical.

#### Scenario: Everyday new code

- GIVEN a user who wants a subagent to write a new command in line with the ones that exist
- WHEN the agent picks the subagent's model
- THEN it picks Opus at low thinking, and not Sonnet

#### Scenario: New code that needs judgment

- GIVEN a user who wants a subagent to write a new cache, with real trade-offs to weigh
- WHEN the agent picks the subagent's model
- THEN it picks Opus at medium thinking, and not Sonnet

#### Scenario: Demanding new code

- GIVEN a user who wants a subagent to write a new module that must agree with six others
- WHEN the agent picks the subagent's model
- THEN it picks Opus at high thinking, and not Fable or Sonnet

#### Scenario: A review that needs judgment

- GIVEN a code change that weighs one goal against another
- WHEN the agent picks the model of the subagent that reviews it
- THEN it picks Opus at low thinking

#### Scenario: A critical code change

- GIVEN a code change where a mistake would irreversibly harm people
- WHEN the agent picks the subagent's model
- THEN it picks Opus at high thinking or more

#### Scenario: Planning with no requirements

- GIVEN a user who wants a subagent to plan a change that has no requirements yet
- WHEN the agent picks the subagent's model
- THEN it picks Opus at extra high thinking, and not Fable

### Requirement: Fable only invents

`right-size-agents` MUST NOT pick Fable, unless the user names it or wants ideas where originality matters most and a wrong one costs little.

#### Scenario: Originality above all

- GIVEN a user who wants ideas nobody would expect, and cares less whether each is right
- WHEN the agent picks the subagent's model
- THEN it picks Fable at low thinking

### Requirement: No job thinks less on the same model

A change to a pick of `right-size-agents` MUST NOT lower the thinking a job gets, unless a stronger family or a newer model takes it. This holds for every provider.

#### Scenario: Two families that are one model at another provider

- GIVEN a pick that moves from Haiku at extra high thinking to Sonnet at low
- WHEN both places are Hydrogen on Google's models
- THEN the pick there stays Hydrogen at extra high thinking

#### Scenario: Simple new code on Google's models

- GIVEN simple new code that moves from Sonnet at extra high thinking to a newer Sonnet at high
- WHEN Google's models are the same as before
- THEN the pick there stays Neon at extra high thinking

#### Scenario: Everyday new code on OpenAI's models

- GIVEN everyday new code that moves from Opus at medium thinking to a newer Opus at low
- WHEN OpenAI's models are the same as before
- THEN the pick there stays Sol at medium thinking

### Requirement: A pick rests on measured results

A change to a pick of `right-size-agents` SHALL state, in its design, results of the old and the new pick at their thinking levels, from benchmarks or trials of the kind of job. The persistent cases of the skill MUST NOT count as such results, because they test only whether an agent picks what the skill says. A new pick MUST NOT score lower than the old one, or cost more for the same results, without a reason in the design.

#### Scenario: A new Sonnet does what an old Opus did

- GIVEN a new Sonnet that at high thinking scores higher than the old Opus did at low
- WHEN an agent changes a pick from Opus low to the new Sonnet
- THEN it picks Sonnet at low thinking or more, and the design shows both scores

### Requirement: No pick loses to a cheaper one

`right-size-agents` MUST NOT keep a pick when another family, at a level the skill picks, scores at least as high on every benchmark of the design for less money on most of them, unless the design gives a reason.

#### Scenario: A stronger family at low thinking costs less

- GIVEN an Opus that at low thinking scores at least as high as Sonnet at extra high on every benchmark, for less money on most
- WHEN an agent sets the picks
- THEN no job gets Sonnet at extra high thinking
