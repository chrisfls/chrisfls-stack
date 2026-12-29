# agent-sizing Specification

## Purpose

How the plugin picks a model and thinking level for an agent it starts, with every provider it supports.

## Requirements

### Requirement: Picks map to every provider by position

`right-size-agents` SHALL name its picks by Anthropic's models, Haiku, Sonnet, Opus and Fable, and SHALL list each supported provider's model families in the same order, fastest first. On another provider, the agent MUST take the newest model of the family in the same place, at the thinking it picked.

#### Scenario: Codex

- GIVEN an agent in Codex, on OpenAI's models
- WHEN the ladder picks Opus at low thinking for a subagent
- THEN it picks a Sol model at low reasoning effort

### Requirement: Google runs only on Hydrogen and Neon

On Google's models, the agent MUST take Hydrogen for a Haiku pick, and for a Sonnet pick at medium thinking or less, and Neon for every other pick. It MUST NOT pick Argon, Carbon or an older Google model.

#### Scenario: A general helper

- GIVEN an agent on Google's models
- WHEN the exceptions pick Sonnet at high thinking for a general helper
- THEN it picks Neon at high thinking

#### Scenario: Finding where work stands

- GIVEN an agent on Google's models
- WHEN the exceptions pick Sonnet at medium thinking
- THEN it picks Hydrogen at medium thinking

### Requirement: Harness files say how to set thinking, not which model

Each harness file under `skills/harnesses/references/` SHALL say, in its entry on starting a subagent with a model and thinking, how to set both, and which value sets extra high thinking where that was checked. It SHALL NOT map picks to models.

#### Scenario: Extra high thinking in Codex

- GIVEN an agent in Codex that picked extra high thinking
- WHEN it starts the subagent with `spawn_agent`
- THEN it passes `xhigh` as `reasoning_effort`

### Requirement: Harness files say how to start a thread on a picked model

Each harness file's entry on starting a thread for a ticket SHALL say how to start it on the picked model, with the picked thinking where the harness is known to take it, or what to give a user who starts it. It SHALL NOT map picks to models.

#### Scenario: A ticket's thread in T3 Code

- GIVEN an agent in T3 Code that picked Opus at medium thinking for a ticket
- WHEN it starts the ticket's thread with `t3_thread_launch`
- THEN it passes the model and its effort as `modelSelection`

### Requirement: Every new thread is sized

`harnesses` SHALL tell the agent to start every new thread on the model that `right-size-agents` picks, whichever skill starts the thread.

#### Scenario: A ticket found during other work

- GIVEN an agent on Haiku that must start a thread for a ticket about a design
- WHEN it looks up in `harnesses` how to start the thread
- THEN it picks the model with `right-size-agents` before it starts the thread

### Requirement: Haiku checks and Sonnet changes code

`right-size-agents` SHALL pick Haiku for finding, collecting and checking, and for simple or everyday analysis in volume that changes nothing. It SHALL pick Sonnet for changing code, in volume too, for simple new code, for other everyday reviews and analysis, and for researching a job to rate it.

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

#### Scenario: Analysis in volume

- GIVEN a user who wants subagents to work out the cause of each of 3,000 support tickets, and to change nothing
- WHEN the agent picks the subagents' model
- THEN it picks Haiku at extra high thinking
- AND it gives each subagent at most 100,000 tokens to read

#### Scenario: Edits in volume

- GIVEN a user who wants a subagent to make 600 everyday edits that each stand alone
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at low thinking, and not Haiku

#### Scenario: Simple edits in volume

- GIVEN a user who wants a subagent to make the same mechanical edit in 2,000 files
- WHEN the agent picks the subagent's model
- THEN it picks Sonnet at low thinking, and not Haiku

#### Scenario: A job nobody has rated

- GIVEN a user in no hurry who cannot tell how hard a job is
- WHEN the agent starts a subagent to research the job and rate it
- THEN it picks Sonnet at low thinking, or Hydrogen at high on Google's models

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

### Requirement: Fable only when the user names it

`right-size-agents` MUST NOT pick Fable, unless the user names it.

#### Scenario: Originality above all

- GIVEN a user who wants ideas nobody would expect, and cares less whether each is right
- WHEN the agent picks the subagent's model
- THEN it picks Opus at high thinking or more, and not Fable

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

### Requirement: Several agents on the same task lead to best-of

`right-size-agents` SHALL name `best-of` for several agents on the same task, so that a request in plain words finds it.

#### Scenario: The user never says best-of

- GIVEN the user asks for four subagents to write the same text blind, and for one text from the best of them
- WHEN the agent sizes the subagents
- THEN it reads `best-of` and runs the round as it says
