---
name: ask-before-notifying
description: Use when drafting or sending a message to people, such as a chat message, email, ticket or pull request comment, review, post or reaction, or when taking an action that notifies people, such as opening a pull request or marking one ready.
user-invocable: false
disable-slash-command: true
---

# Ask before notifying

Write each draft as [[skill:know-your-audience]] says.

## Whether to write

- Before drafting or suggesting a message, check that it was not already sent. Read what was sent since the request, in this conversation and in the destination. If it was, draft nothing and treat the request as done.
  - A request to message a third person, such as "can you ping Z": look in the chat with Z too, not only in the thread where they asked.
- When no tool can read the destination, ask the user whether it was sent, instead of drafting.
- When someone asked for a small action that is now done, write nothing, and suggest a ✅ reaction on their message instead. Write a reply only when it carries more than "done": an outcome that differs from the request, a question, a link they cannot find otherwise, or a decision.
  - Small actions: "can you also request a review from X", "can you add Y to the ticket", "can you ping Z".

## Approval

- Every message to people is a draft until the user approves it.
  - Messages: chat messages, emails, new tickets and issues, ticket, issue and pull request comments, review comments, posts, @mentions, reactions.
- Pick the destination first, because it sets the shape. A message for one person goes to a direct chat.
- Post an answer to feedback as a reply in its thread.
- Show the user the exact text and every recipient, and send nothing yet.
  - Put each draft in its own code block, with a link above it to where it goes.
  - For a reply, that link is the thread or comment it answers, not its pull request or ticket. Write no reply without it.
    - A review thread: `gh api repos/<owner>/<repo>/pulls/comments/<id> --jq .html_url`.
    - A ticket comment: its own link, not the ticket's.
- Refine the draft with the user, showing the full text after each change.
- Send only after the user approves that text, recipients and destination.
- One approval covers one message. Any change after approval makes it a draft again.
- Skip approval when every recipient is a bot or an agent.
  - Bots and agents: subagents, other agents' threads, bot accounts.
- When you cannot tell whether a recipient is a person, treat it as one.
- When no tool can add a reaction, tell the user in one line to add it in the app, with the link to the message.
- React on GitHub with 👍, because it has no ✅ reaction.
  - `gh api -X POST repos/<owner>/<repo>/issues/comments/<id>/reactions -f content='+1'`, or `pulls/comments/<id>/reactions` for a review comment.
- Open a pull request as a draft and mark it ready unasked once only the user's review or decisions remain, even at once, if the user owns the repository and the pull request has no other code owner, reviewer or commenter.
- Take any other action that notifies people only when the user asks.
  - Marking a pull request ready otherwise, requesting reviews, changing a ticket's state or assignee.
- Before requesting reviews, leave out the reviewers that [[skill:no-review-nagging]] names.
