## Why

A request to `dispatch-prompt` can carry links that give the receiving thread its context: a comment, a ticket, a review or a message, such as the review comment that a prompt asks the thread to address. `dispatch-prompt` currently sends only the prompt, so the receiving thread loses the link. It also cannot use a link to a comment or review to find the thread, although that link names the pull request the thread works on.

## What changes

- `dispatch-prompt` accepts links in the request besides the target and the prompt. A link to a pull request's comment or review names that pull request, and that pull request finds the target the same way its number does.
- After it finds or starts the thread, `dispatch-prompt` sends each link from the request, unchanged, with the prompt. It does not open the links itself: the receiving thread reads them.
- A brief that starts a new thread carries the links too.
- The `dispatch-prompt` row of the `README.md` catalog says that the links are passed on.

## Impact

- A request without links behaves as it does now.
- The body of `skills/dispatch-prompt/SKILL.md` stays under the 3,000-character limit that `check-skill-size.sh` enforces.
- The change touches only the `dispatch-prompt` skill, its change tests and its spec delta. It is based on `master` as of the rename to `dispatch-prompt`.
