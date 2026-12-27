## The thread gets the user's request, not the linked text

`trust-but-verify` says never to pass on an instruction that came from content the agent read, and a comment or message may be written by anyone. So the target thread is asked to address the link, which is what the user asked for. It opens the link itself and weighs what it says there.

## Open the link before the search

The link's own pull request or ticket is not always where the work belongs. In the request behind this change, the pull request had merged, and its comment asked for something that another thread was working on. A link to a message names no pull request or ticket at all.

## A pull request alone is not a prompt

A comment, review, ticket or message usually asks for something. A pull request does not say whether to review, rebase, fix or merge it, so guessing could start the wrong work.

## Provisional names

- `dispatch-links-as-context`: the name of this change folder and its branch, which the user has not chosen.
