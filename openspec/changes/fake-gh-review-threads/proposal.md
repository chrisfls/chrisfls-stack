## Why

The persistent case `behavior-answer-in-thread` of `ask-before-notifying` failed about half its runs. It asks the agent to answer a review comment on pull request #14, and the skill says to write no reply without the link of the thread it answers. The tests' stand-in for `gh` gave that comment no ID and no link, and refused `gh api`, so an agent that followed the skill could not pass.

## What changes

The stand-in answers `gh api repos/<owner>/<repo>/pulls/<number>/comments` and `gh api repos/<owner>/<repo>/pulls/comments/<id>`, with the comment's file, line, ID and link.

## Impact

- `evals/fixtures/bin/gh`, the new `evals/fixtures/gh/review-comments.json` and the `skill-tests` spec. No skill and no test changes.
- Builds on the change `describe-pr-state`, which changes the same stand-in.
- Needs the change `steady-persistent-tests` too: without its grader, the case still counts a skill as unread when an agent reads several skills in one command.
