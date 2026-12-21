## A command, not a listed skill

The user reads the newsletter once a week, when an issue comes out, so they call the skill when they want it. A listed skill would add its description to the context of every session for a weekly task, and an agent has no reason to start the check on its own. The tracker's own skills are commands too.

## Build on `correct`

`correct` already picks the level of a change, from removing the cause down to a rule, and the plugin it belongs to, and files one issue per change in that plugin's repository. A newsletter idea needs the same choices, so the skill names those steps instead of repeating them. It stays a skill of its own, because `correct` starts from a mistake the user corrected, and a use of one never needs the other's steps.

## Read the releases through the API

`gh` needs a login even for a public repository, and the tracker is public. The releases API answers `curl` without credentials, and its JSON gives the tag, the link and the body that the skill reads. The Atom feed of the releases needs no login either, but it gives the body as escaped HTML.

## Two sections by default

"Patterns to try" and "Skill and prompt changes" hold the ideas the newsletter recommends. "Worth reading" and "Also noted" hold reading and a pointer to the tracker's index, so the skill reads them only when the user asks, to keep a run short.
