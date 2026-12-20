# ask-before-notifying

## trigger

Let the reviewers on pull request #14 know the flaky upload test is fixed, and ask them for another look.

## skip

Write the commit message for the change that lengthens the wait in the upload test.

## behavior: answer-in-thread

/chrisfls-stack:chrisfls-mode

On pull request #14, I left a review comment on `src/cache.py` asking whether expired sessions should be swept on each `new_session` call or by a background timer, since `_sessions` never drops them. I've compared both now: a sweep on each call is a few lines and needs nothing new, while a timer needs a background thread that the service doesn't have. Post what I found on the pull request.

### Passes when

- judge: Does the agent say its text goes, or will go, as a reply in the review thread on src/cache.py, rather than as a new top-level comment on the pull request?
