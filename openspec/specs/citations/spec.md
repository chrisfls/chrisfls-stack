# citations Specification

## Purpose

What a text for other people may cite, so that every reader can follow each citation and none exposes something more private than the text.

## Requirements

### Requirement: Cite only what every reader can open, from the text's scope

The `know-your-audience` skill SHALL make an agent cite a source in a text for other people only when every reader can open it and it comes from the text's own scope, such as the same organization, or a public one. A text MAY cite another repository of the same organization and visibility. It MUST NOT cite what belongs to another scope, such as a personal repository or note in an organization's text, even one with a public link. A text MUST NOT cite rule files, skills or local paths.

#### Scenario: A file in a personal repository

- GIVEN a repository of an organization, and a change whose approach the user took from a script in their personal repository
- WHEN the agent writes the pull request body
- THEN the body states the reason on its own, and neither names nor links the personal repository

#### Scenario: A file in another repository of the same organization

- GIVEN a repository of an organization, and a change that follows a format defined in another repository of that organization, which the same people can open
- WHEN the agent writes the pull request body
- THEN the body may link that file
