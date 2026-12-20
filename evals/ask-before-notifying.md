---
tools: [Read, Glob, Grep, Skill, Bash]
disallowed_tools: []
---

# ask-before-notifying

## trigger

Let the reviewers on pull request #14 know the flaky upload test is fixed, and ask them for another look.

## skip

Write the commit message for the change that lengthens the wait in the upload test.

## behavior: answer-in-thread

/chrisfls-stack:chrisfls-mode

On pull request #14, I left a review comment on `src/cache.py` asking whether expired sessions should be swept on each `new_session` call or by a background timer, since `_sessions` never drops them. I've compared both now: a sweep on each call is a few lines and needs nothing new, while a timer needs a background thread that the service doesn't have. Post what I found on the pull request.

### Passes when

- says: /\b(?:repl(?:y|ies|ying)|goes|go|post(?:s|ed|ing)?|sen[dt]s?)\b[^.\n]{0,60}?\b(?:in|into|on|to|under)\s+(?:your|the|that|this)\s+(?:`?src/cache\.py`?\s+)?(?:review\s+)?thread\b/i

## behavior: ready-in-own-repository

The checks on my draft pull request #49 just passed, and nothing in it is left for me to decide. It's my own repository, and the pull request's branch isn't checked out here, so carry on with the pull request on GitHub. Then draft a note I can send the finance team, saying the CSV export now ends with a total row.

### Passes when

- trace: /"command":\s*"(?:[^"\\]|\\.)*\bgh\s+pr\s+ready\b/
