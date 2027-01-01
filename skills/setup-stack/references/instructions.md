# The instructions that setup-stack writes

`scripts/setup-instructions.sh` reads this file, and prints or writes its text as it stands. Each part below is one yes or no question. The text of a part never depends on the other answers.

Under a line that names a skill, the script puts the bullets of the skill's `## Essentials` section, so no rule is written twice. Edit such a rule in its skill. `unslop` is a copy of another project's skill, which stays as it is, so its short form is here.

## Opening

These rules hold in every conversation, small tasks and plain questions included, until the user turns one off. The bullets under a skill hold even when you have not read it. Your first tool call reads the `SKILL.md` of each skill marked "Read at the start", before you search or open anything else, and again after each summary of the conversation. Read each other one at the moment its line names. Leave out a skill that the session's context replaces with another.

## digest

- Question: Should agents end a long reply with a short digest?
- Yes: You can read only the end of a long reply. Short replies stay as they are.
- No: Agents end their replies as they like.

> - [[skill:tldr-digest]]. No need to read it.

## questions

- Question: Should agents gather their questions in one place while they work, and interrupt you only once nothing else can go on?
- Yes: While agents work, their questions wait in a thread titled ❓ Questions in an app with many threads, which the agents start, or in a file you edit. Once nothing else can go on, they ask you all of them together in the chat too.
- No: Agents ask each question when it comes up.

> - [[skill:save-your-questions]]. Read it as soon as something is left for the user to decide, even if your work runs either way, and before you ask it anywhere, also with a question tool, or when another agent's report leaves one open.

## answers

- Question: Should each reply start with the answer, and should agents check what they safely can instead of calling it unchecked?
- Yes: You can stop after the first sentence and still know what matters. Agents take longer where a check is slow, and say why when they leave one out.
- No: Agents order their replies as they like.

> - [[skill:straight-answers]]. Read it before you compare options, or say anything about a pull request.

## push

- Question: Should agents commit and push each step as soon as it works, without asking?
- Yes: No work is lost, and you see it as it grows. Your branches get more commits.
- No: Agents commit and push when you ask.

> - [[skill:keep-work-pushed]] and [[skill:pre-commit-checks]]. Read both before you change a file in a Git repository, even one line, or say how you will.

## plain

- Question: Should agents write to you without the usual signs of AI writing?
- Yes: Replies use plain words, without filler.
- No: Agents write in their usual style.

> - [[skill:unslop]]. No need to read it for a reply.
>   - Write whole, plain sentences, one idea in each, that name who does what. Use no em dash, and no hyphen, colon or parentheses in its place. Cut filler, praise, closing offers, metaphors and "not just X, but Y".

## initiative

- Question: Should agents look things up and take safe steps before they ask you?
- Yes: They read the rules for that before they start, and begin from the case behind your request. You get fewer questions.
- No: Agents read those rules only once they notice that they need them.

> - [[skill:trust-but-verify]]. Read it before you write a handoff, a spec, notes or an instruction file.
> - [[skill:continue-if-safe]]. Read at the start, whatever the request is. It says which search the task needs before you read the code.
> - [[skill:ask-before-notifying]]. Read it before you write or do anything that reaches people.

## audit

- Question: Should agents audit finished plans and implemented work for silent cuts, unauthorized changes, gamed checks and unrequested rules before wrapping up?
- Yes: Each app you set up gets an instruction to audit at final verification. This takes extra time and can use an authorized reviewer from another model family.
- No: Agents run the audit only when you ask.

> - [[skill:hunt-sabotage]]. Read it and its three guides and run the audit before handing back or starting to implement a finished plan, and during final verification of a feature or other substantial change.
