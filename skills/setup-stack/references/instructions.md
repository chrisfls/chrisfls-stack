# The instructions that setup-stack writes

`scripts/setup-instructions.sh` reads this file, and prints or writes its text as it stands. Each part below is one yes or no question. The text of a part never depends on the other answers.

## Opening

Your first tool calls in every conversation read the `SKILL.md` of each skill below, all of them at once, together with any other skill the task needs. Search or open nothing else before that. Do so for a small task or a plain question too: they say how to work with this user and how to write each reply, so they apply to all of them. Read them all again after each summary of the conversation, and say in each summary, with their names, that you must. Follow them until the user says otherwise. Leave out a skill that the session's context replaces with another.

## digest

- Question: Should agents end a long reply with a short digest?
- Yes: You can read only the end of a long reply. Short replies stay as they are.
- No: Agents end their replies as they like.

> - [[skill:tldr-digest]], whenever you write the last message of a turn.

## questions

- Question: Should agents hold their questions until nothing else can go on, then ask them together?
- Yes: You are interrupted once, with every open question at the same time.
- No: Agents ask each question when it comes up.

> - [[skill:save-your-questions]], whenever you have a question for the user, or another agent's report leaves one open.

## answers

- Question: Should each reply start with the answer, and mark what the agent did not check?
- Yes: You can stop after the first sentence and still know what matters.
- No: Agents order their replies as they like.

> - [[skill:straight-answers]], in every reply to the user.

## push

- Question: Should agents commit and push each step as soon as it works, without asking?
- Yes: No work is lost, and you see it as it grows. Your branches get more commits.
- No: Agents commit and push when you ask.

> - [[skill:keep-work-pushed]] and [[skill:pre-commit-checks]], whenever you change a file in a Git repository, even one line, or say how you will. End each reply about an open pull request with a line of its full URL, whether it can merge now, and what the user does next.

## plain

- Question: Should agents write to you without the usual signs of AI writing?
- Yes: Replies use plain words, without filler.
- No: Agents write in their usual style.

> - [[skill:unslop]], in every reply to the user: write it without the patterns the skill lists, with no separate correcting pass.

## initiative

- Question: Should agents look things up and take safe steps before they ask you?
- Yes: They read the rules for that before they start, and begin from the case behind your request. You get fewer questions.
- No: Agents read those rules only once they notice that they need them.

> - [[skill:continue-if-safe]], whenever you start a task, answer a question about the project, or are about to ask the user something. It says which search the task needs before you read the code. A complaint, or a change asked for in general words, needs its case, found with `find-case.sh`, and the user's notes do not replace it.
> - [[skill:ask-before-notifying]], whenever something you write or do reaches people. A comment that only the user sees, in a repository where nobody else takes part, needs no approval: post it.
