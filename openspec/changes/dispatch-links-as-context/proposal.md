## Why

The maintainer ran `dispatch-prompt` with nothing but the link of a pull request comment. The agent asked what to send and did nothing else, although the comment said what was wanted. It followed the skill, which says to ask for a prompt before any search when the request holds none. The maintainer had to answer that the agent should read the link and dispatch something to address the comment.

That rule came from an earlier request, of two issue links and nothing else. There too, the maintainer never wrote a prompt, and the thread that was started got "work on each as its own text asks". In both requests, the link was the prompt.

## What changes

- A link alone to a comment, review, ticket or message is the prompt. `dispatch-prompt` opens it to find the right thread, and asks that thread to address it.
- For any other target alone, such as a pull request, `dispatch-prompt` still asks for a prompt before it searches, because the target does not say what to do.

## Impact

- The persistent case `ask-for-a-missing-prompt` used two issue links, which now count as the prompt. It now uses a pull request's link.
- Some lines of the skill are shorter, with the same meaning, to keep it under the size limit.
- `skip-settled-threads`, whose requirement this change modifies, must be archived first.
