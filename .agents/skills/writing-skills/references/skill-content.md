# Skill content

A skill holds reference content, task content or both, which is mixed content. Most task skills should be mixed.

## Start from the failure

A request to change a skill, even one worded as a feature, usually comes from something that just went wrong. Find that case before you choose the change:

- Search the user's past sessions, newest first, for the request that went wrong, with `scripts/find-case.sh --all <word>...`, or as "Find earlier sessions on a ticket or branch" in `skills/harnesses` says. Read what the agent did, and which line of the skill led to it.
- Replay the user's own words from that session as the change test, and check that it fails without your change.
- Ask the user for an example, or advise against the change, only when the search finds no case.

## Reference

Knowledge and patterns the agent follows in its work, such as what to check before a message reaches people, in `ask-before-notifying`. A mode is reference that the user turns on, such as `hurry-mode`.

## Task

The steps of one procedure, such as rebuilding a stack of branches, in `restack`.

- Write it as task content even when a script could run the steps. The `stack-principles` repository skill says when a script is worth having.

## Prefer reference

Write a skill as reference where you can, even one the user starts as a command: the patterns and principles the agent should weigh at any stage of the work. The agent may then proceed less consistently, but it works out what each task needs and what it can skip, and handles what nobody foresaw, instead of spending time on fixed steps that often do not matter to the task at hand.

Teach the concept, and stop there. A line that says in what order or through which steps to apply it takes a choice from the agent, who makes it better with the task at hand. Signs that a skill has become too rigid: numbered steps whose order prevents nothing, a step the agent would take anyway, a branch for every case.

- A task written as reference is a spec of the work: its deliverables in order, each a to-do that opens with a verb and says what makes it done, such as an approval or a passing check, then the rules the work respects. The agent chooses how to meet them. Such a skill is mixed content, such as `ship-task`.
- Name a skill whose way is required as binding, such as "opened as `chrisfls-stack:ask-before-notifying` says".

## When to keep steps

Keep numbered steps where:

- their order prevents harm that no later step undoes, such as checking a branch before deleting it;
- the skill applies because the agent's own judgment has failed, such as `stop-digging`;
- every run must give the same result, such as a line that another agent reads;
- agents have shown a way that fails, such as starting over when the work was called again;
- or the agent would not know how, such as the merge flags in `restack`.

## Mixed content

Expect most task skills to be mixed: what can be written as reference is, and steps stay only where "When to keep steps" says, such as `ship-task`, with its deliverables in order and its rules.

- Mix them only when the reference serves the task alone. Put knowledge that also matters outside the task, such as how to word a commit message, in a skill of its own that the task names. An agent that does that work without starting the task never loads the task skill, so it would act one way inside the task and another outside it.
- A skill holds both only when every use needs both. Otherwise split it, so that each load reads only what it needs.
