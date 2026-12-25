## ADDED Requirements

### Requirement: A new model version costs one review

The repository SHALL keep a repository skill with the rules by which a model gets a job, the scores and costs of each model at each thinking level in one file, and a script that compares them. An agent that updates the picks MUST settle them by those rules, and give the maintainer one table of the jobs that change.

#### Scenario: A new Fable

- GIVEN a new Fable that scores higher than Opus at extra high thinking on every benchmark, and is as reliable
- WHEN an agent updates the picks
- THEN Fable gets the hardest planning, and no other job moves
- AND the pull request shows those jobs in one table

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

### Requirement: A correction becomes a rule

When the maintainer corrects a pick, the agent SHALL add the reason to the skill's rules in the same pull request.

#### Scenario: A pick the rules got wrong

- GIVEN a pull request that moves everyday reviews to Haiku, and a maintainer who wants them on Sonnet
- WHEN the agent applies the correction
- THEN the skill's rules say why everyday reviews stay on Sonnet
