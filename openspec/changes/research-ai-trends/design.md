## A command, not a listed skill

The user reads the newsletter once a week, when an edition comes out, so they call the skill when they want it. A listed skill would add its description to the context of every session for a weekly task, and an agent has no reason to start the research on its own. The tracker's own skills are commands too.

## Draft issues to discuss, not changes

An idea that the skills lack is a candidate, not a decision. Whether it fits how the user works, and which skill or level it would go in, is what the discussion in the issue settles. So the skill drafts an issue that asks that question, and leaves the change to whoever takes the issue up once it is settled. A draft that proposed a change would read as decided before anyone discussed it. For the same reason the skill does not use the steps of `correct` that pick a change's level and plugin and file the change as decided.

## Read the releases through the API

`gh` needs a login even for a public repository, and the tracker is public. The releases API answers `curl` without credentials, and its JSON gives the tag, the link and the body that the skill reads. The Atom feed of the releases needs no login either, but it gives the body as escaped HTML.

## Two sections by default

"Patterns to try" and "Skill and prompt changes" hold the ideas the newsletter recommends. "Worth reading" and "Also noted" hold reading and a pointer to the tracker's index, so the skill reads them only when the user asks, to keep a run short.

## "Edition", not "issue"

The skill calls each release of the newsletter an edition, because "issue" already names what the skill drafts.
