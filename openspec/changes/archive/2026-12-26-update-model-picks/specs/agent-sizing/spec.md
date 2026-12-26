## ADDED Requirements

### Requirement: A new model version costs one review

The repository SHALL keep a repository skill with the rules by which a model gets a job, the scores and costs of each model at each thinking level in one file, and a script that prints the ladder they make: the levels worth using, the levels another one beats, and where each model jumps to the next. An agent that updates the picks MUST settle them by those rules, and give the maintainer one grid of the jobs with each pick that changed.

#### Scenario: A new Fable

- GIVEN a new Fable that scores higher than Opus at extra high thinking on every benchmark, and is as reliable
- WHEN an agent updates the picks
- THEN Fable gets the hardest planning, and no other job moves
- AND the pull request shows that in the grid

#### Scenario: A new version does everyday work with less thinking

- GIVEN a new Opus that at low thinking beats the old one at medium on every benchmark
- WHEN an agent updates the picks
- THEN the new code that went to Opus at medium goes to Opus at low
- AND planning keeps its thinking

#### Scenario: A new Sonnet beats Opus for less money

- GIVEN a new Sonnet that at high thinking beats Opus at low on every benchmark, for less money on most
- WHEN an agent updates the picks
- THEN everyday new code goes from Opus to Sonnet
- AND reviews that need judgment stay on Opus

#### Scenario: A thinking level that a new version beats

- GIVEN a new Sonnet that at low thinking beats Haiku at extra high, for less money
- WHEN an agent updates the picks
- THEN the jobs of Haiku at extra high go to Sonnet at low
- AND the jobs of Haiku at low and medium stay

#### Scenario: A benchmark that does not measure the work

- GIVEN a new Sonnet that at low thinking beats Haiku at extra high on the AA Index, the only benchmark both have
- WHEN an agent updates the picks
- THEN analysis in volume that only reads stays on Haiku at extra high
- AND simple edits go to Sonnet at low

### Requirement: The rules explain the picks so far

The skill SHALL keep a history of the ladder, the jumps and the grid of each release. Its rules MUST turn each grid there into the next one. When a rule changes, the agent MUST check that again.

#### Scenario: A past release, done again

- GIVEN the grid for Sonnet 5.5 and Opus 5.5, and the scores of Sonnet 5.6 and Opus 5.6
- WHEN an agent that has not seen the later grid applies the rules
- THEN it gets the grid for Sonnet 5.6 and Opus 5.6

### Requirement: A correction becomes a rule

When the maintainer corrects a pick, the agent SHALL record the reason in the history, and change the rule that gave the wrong pick, in the same pull request.

#### Scenario: A pick the rules got wrong

- GIVEN a pull request that moves everyday reviews to Haiku, and a maintainer who wants them on Sonnet
- WHEN the agent applies the correction
- THEN the rules keep everyday reviews on Sonnet, and the history says why
