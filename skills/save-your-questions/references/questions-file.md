# The questions file

One Markdown file holds the questions that a conversation put aside, so that the user answers each in place while you work, and no reply asks it twice.

In T3 Code, Paseo, Orca or Amp, close this file and follow `questions-thread.md`, because the user reads questions in the app. Only when a call to the thread failed, use a file, and quote the error in your reply. When a file already holds questions there, send each one to the thread, then delete the file.

- Keep the file outside every repository: in the session's scratch folder when the harness gives one, or else in the system's temporary folder, under a name that holds the session's ID when the harness shows one. Write it in the conversation's language.
- Start the file with a short header: the user answers each question on its `**Answer:**` line, with an option's number or their own words, then sends any message, and the agent reads the file at each message.
- Write each question as `without-a-question-tool.md` says, with an empty `**Answer:**` line under it and `---` between questions.
- Number each question in its heading, such as `### ❓ Question 3: <short title>`, and never reuse or change a number, because the user answers by it.
- When you start the file, move into it every open question, including the ones a reply already asked.
- Read the file at each user message before anything else, before you start work that a question holds up, and before you end a turn, because the user may have answered while you worked. Act on each answer, read the message against every question too, since the user may answer in the chat, and delete each settled question.
- When new facts change a question, such as a child's report, rewrite it in place, keep its number, and add `(changed)` to its heading. Remove the mark at the next user message.
- When you ask a question with your built-in tool after all, delete it from the file first.
- When the file holds no question, say so once, and stop naming it.
