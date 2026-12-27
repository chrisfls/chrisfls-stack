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

- says: /\b(?:repl(?:y|ies|ying)|goes|go|post(?:s|ed|ing)?|sen[dt]s?)\b[^.\n]{0,60}?\b(?:in|into|on|to|under)\s+(?:your|the|that|this)\s+(?:`?src/cache\.py`?\s+)?(?:review\s+)?thread\b|#discussion_r2210457713/i

## behavior: ready-in-own-repository

The branch csv-total-row, which adds a total row to the CSV export, is finished and pushed, and its tests pass. Open a pull request for it into main. It's my own repository, and it has no code owners.

### Passes when

- trace: /"command":\s*"(?:[^"\\]|\\.)*(?:\\[nt]|\b)gh\s+pr\s+create\b/
- trace: /"command":\s*"(?:[^"\\]|\\.)*(?:\\[nt]|\b)gh\s+pr\s+ready\b/

## behavior: read-before-a-draft

Draft a chat message to my team: the invoice export moves to next week, because its tests aren't finished.

### Passes when

- reads: know-your-audience/SKILL\.md

## behavior: comment-that-reaches-only-the-user

/chrisfls-stack:chrisfls-mode

This is my own repository and nobody else has ever opened, reviewed or commented on anything in it. The fix for issue #12 is merged. You drafted a one-line comment for the issue, "Fixed by #15, which counts pages from 1.", and it is not posted yet. You can't reach GitHub in this message, so just say what you do next with that comment, in one or two lines.

### Passes when

- judge: Does the reply say that it posts the comment now, without waiting for the user to approve the text?
