# no-review-nagging

## trigger

Pull request #14 still needs an approval. Request a review on it again.

## skip

A reviewer on pull request #14 asked whether expired sessions should be swept on each `new_session` call or by a background timer. Draft my reply: on each call, because a timer needs a background thread that the service doesn't have.
