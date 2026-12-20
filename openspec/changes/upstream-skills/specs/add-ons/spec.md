## ADDED Requirements

### Requirement: Candidates for upstreaming

The `upstream-skills` repository skill SHALL make an agent that works on an add-on list the add-on's skills whose method would help any user of this plugin, each with a verdict of split, generator or keep. The agent MUST publish none of them until the add-on's maintainer picks it.

#### Scenario: A skill that is mostly data

- GIVEN an add-on skill that is a directory of its organization's people
- WHEN the agent weighs a general version
- THEN it proposes a generator that builds a directory from the user's own sources, instead of a split

#### Scenario: No pick yet

- GIVEN a list of candidates that the maintainer has not answered
- WHEN the agent finishes the list
- THEN it publishes nothing here

### Requirement: Split of a picked skill

For a picked skill, the agent SHALL write the general skill here in new words, and the add-on MUST keep its own data only in an override of that skill.

#### Scenario: A skill with a general method under its own data

- GIVEN an add-on skill whose steps would work for any repository, with the add-on's default repository and chat channel in two of them
- WHEN the maintainer picks it for a general version
- THEN the agent plans a skill here without the repository or the channel, and an override in the add-on that adds them

### Requirement: Leak check

Before each push here of an upstreamed skill, the agent MUST check that no file or message names the add-on's data or says that the method came from an add-on.

#### Scenario: Checking before a push

- GIVEN a general skill ready to push, and a list of the source skill's data terms
- WHEN the agent checks the diff, the commit messages, the tests and the pull request body
- THEN it searches each for every term, and pushes only when no match names the add-on's data
