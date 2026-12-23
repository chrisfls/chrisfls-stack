## MODIFIED Requirements

### Requirement: Picks map to every provider by position

`right-size-agents` SHALL name its picks by Anthropic's models, Haiku, Sonnet, Opus and Fable, SHALL name the versions the picks were set for, and SHALL list each supported provider's model families in the same order, fastest first. On another provider, the agent MUST take the newest model of the family in the same place.

#### Scenario: Codex

- GIVEN an agent in Codex, on OpenAI's models
- WHEN the ladder picks Opus at low thinking for a subagent
- THEN it picks a Sol model, at high reasoning effort

### Requirement: Google runs only on Hydrogen and Neon

On Google's models, the agent MUST take Hydrogen for a Haiku pick, and for a Sonnet pick at low thinking, and Neon for every other pick. It MUST NOT pick Argon, Carbon or an older Google model.

#### Scenario: A general helper

- GIVEN an agent on Google's models
- WHEN the exceptions pick Sonnet at medium thinking for a general helper
- THEN it picks Neon at extra high thinking

#### Scenario: Finding where work stands

- GIVEN an agent on Google's models
- WHEN the exceptions pick Sonnet at low thinking
- THEN it picks Hydrogen at high thinking

## ADDED Requirements

### Requirement: Other models get more thinking

When a Sonnet or Opus pick runs on another provider's model, or on an older version than the one it was set for, the agent MUST raise the picked thinking two levels, up to extra high.

#### Scenario: A harness that has no Opus 5.6

- GIVEN an agent whose harness starts Opus 5.5 at most
- WHEN the ladder picks Opus at low thinking for a subagent
- THEN it picks Opus 5.5 at high thinking

### Requirement: A pick rests on measured results

A change to a pick of `right-size-agents` SHALL state, in its design, results of the old and the new pick at their thinking levels, from benchmarks or trials of the kind of job. The persistent cases of the skill MUST NOT count as such results, because they test only whether an agent picks what the skill says. A new pick MUST NOT cost more for the same results, or score lower than the old one, without a reason in the design.

#### Scenario: A new Opus comes out

- GIVEN a new Opus that scores higher at low thinking than the old one did at high
- WHEN an agent changes the pick of a total from Opus high to Opus low
- THEN the change's design shows both scores, at both thinking levels

### Requirement: Fable only by name

`right-size-agents` MUST NOT pick Fable, or max thinking, for any job unless the user names it.

#### Scenario: Planning with no requirements

- GIVEN a user who wants a subagent to plan a change that has no requirements yet
- WHEN the agent picks the subagent's model
- THEN it picks Opus at high thinking, and not Fable
