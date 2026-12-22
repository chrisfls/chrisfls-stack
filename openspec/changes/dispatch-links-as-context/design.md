## Pass the links on, do not open them

`dispatch-prompt` runs in a thread that may have no tools for the link's service, and it would spend its own context reading a comment, ticket or message that the receiving thread will read anyway. So it sends each link unchanged, and the receiving thread opens it with the tools it has. The only thing `dispatch-prompt` reads from a link is the pull request number and repository of a comment or review link, which the URL carries.

## A link finds the target only by its pull request

A link to a comment or review belongs to one pull request, so it matches a thread the way that pull request's number does. A link to a ticket or a message does not reliably name a thread, so it is passed on as context and the target is found from the rest of the request, as before.

## Provisional names

- `dispatch-links-as-context`: the name of this change folder, and of the branch it is committed on, which the user has not chosen.
