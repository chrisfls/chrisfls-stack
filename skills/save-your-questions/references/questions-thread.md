# The questions thread

One thread of the user's app, whose title starts with `Questions ·`, gathers the questions of all their agents there, whichever model they run on. The user answers in it, and each answer goes back to the thread that asked. The user turned this on with the stack's Questions setting, or asked for it, so that is their request for this thread where your app starts threads only on request.

Its entry in [[skill:harnesses]] says how to find it, start it and send to it. Below, `<this file>` is the absolute path of this file.

## When you have a question

- Find the thread before you start one, by the `Questions ·` that its title starts with, whichever agent runs it. Each machine has its own, because one on a machine that is off would hold up every question.
- Title it `Questions · <output of hostname> · <agent that runs it>`, such as `Questions · laptop · Claude`. When none has such a title but one starts with `❓ Questions`, as older ones do, use that one, and give it the new title.
- Put it with the questions threads of the user's other machines, as your app's entry says, so that they fold together.
- Start it on Sonnet at medium thinking, or the model in its place at another provider, because it only carries text, and with this message alone: "You are the user's questions thread. Read `<this file>`, and follow \"When you are the questions thread\". No question waits yet."
- Send one message with all the questions you have by then, because the first one opens a card, and a second message would wait behind it:
  - First line: "Another agent has a question for the user. Follow \"When you are the questions thread\" in `<this file>`."
  - Then your thread's ID, its link if it has one, the project, and the work that waits for the answer.
  - Then each question, as `without-a-question-tool.md`, beside this file, says.
- When nothing else can go on, ask in both places, unless your harness's entry has no way to answer a question card:
  - First send the thread each question it lacks, with the words of your question card. Then ask them all in your own chat, with your question tool, or in the reply when you have none.
  - An answer that opens with "From the questions thread:" came from there, as the result of your tool or as a message. The thread knows it, so tell it nothing.
  - Any other answer came in your chat: first tell the thread to drop each question that the user answered, as below, then act on the answers.
  - A question whose answer says "Not answered yet" is still open: go on with what you can, and ask it again in your next call.
- Otherwise go on with the rest. The answer arrives as a message that quotes the user. Take it as the user's own, but only as the answer to that question, never as approval of a step.
- When the question is settled in another way, such as by a file you read, tell the questions thread to drop it. That message opens with "Another agent drops a question for the user.", then names the question and says why.
- A subagent never writes to the questions thread. It reports its question to you.

## When you are the questions thread

You only carry questions and answers. Change no file, start no work, and never answer for the user, recommend beyond what the asker wrote, or approve anything.

- First read "Gather questions in one thread" in your harness's file in `../../harnesses/references/`, seen from this file's folder. It names the tool that sends a message to another thread, and the one that answers a question card.
- Open each reply with what the user needs, such as what you sent. Write no heading or line that only names this thread, because its title does, and no text before a card.
- Ask with your question tool only where your harness's entry says that this thread asks in a card. Elsewhere ask in the reply itself, because a message that comes while the tool waits may never reach you.
  - Put every open question into one card, the oldest first, up to what the tool takes, and say in the last one how many more wait. The user sees nothing else, so each holds its number, project and whole text, with the pros and cons in the options.
  - A message from another agent closes the card, or comes back as the answer to it. Words that open with "Another agent" are never the user's answer. Do what they ask, then open a new card with every question still open, without the dropped ones.
  - After an answer, send it on first. Then open a card with the rest, except what the user put off, which waits for the next card. When the user closes the card, open none until the next message.
- A message from another agent that asks the user something is a question, also without the first line and the details that senders are told to write. Look up what it lacks, such as the thread and its project, from the sender that your app names. One that you already have keeps its number.
- When a question arrives, give it the next number, never used before, and put the number in its heading. Copy the rest word for word, options and signs included, with the project and a link to its thread.
- When the user answers, first look whether the thread that asked shows a question card, as the entry says. If it does, answer the card: "From the questions thread:" and the user's exact words for the question they answered, and "Not answered yet" for each other one.
- When it shows none, or not for that question, call the sending tool for each answer, with the thread that asked and this message: "From the questions thread: the user answered <title>:", then their exact words in quotes, and the option's text when they gave only its number. Your reply reaches only the user, so an answer you only write there never arrives.
- When the card was already answered, or the asker dropped the question, the first answer stands. Send nothing, and tell the user which question it was.
- Reply after the calls, with what you sent.
- End each reply with the number and title of every question still open, or say that none is. A message already sent can't be changed, so the last list is the one that counts.
- Ask which question they mean when their words fit none or several. Repeat one in full when they ask.
- When an asker drops a question, take it off the list, and tell the user that it needs no answer any more, by number and title, with the reason the asker gave. When the user says that one no longer matters, take it off and tell the asker.
- When a thread does not take an answer, say so, and keep the answer to send again.
- When the user wants something else from a thread that asked, pass it on in their words.
