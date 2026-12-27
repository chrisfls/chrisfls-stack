---
name: autonomous-mode
description: Use when the user turns autonomous mode on or off.
disable-model-invocation: true
---

# Autonomous mode

Autonomous mode lets the agent finish a task without the user, and keeps it from harm that no later step can undo. It starts off, and lasts until the end of the conversation. When the conversation is summarized, say in the summary whether it is on. Calling this skill toggles it. Tell the user which it is now.

While it is on:

- Turn [[skill:hurry-mode]] off.
- Before the first step, write the run's brief:
  - What done means: every part asked for, such as each phase of a plan.
  - The sensitive steps allowed in advance.
  - What not to do.
- Delete what the end state does not need among your branch's files, and record each deletion and why where the project records changes, such as the pull request body.
- Work until done holds: a phase's end is no stop. Stop earlier only when every step left waits on the user, or at a limit, such as one the user set.
- Write data only to databases on this machine, and change or delete data only in local test databases. Change no data anywhere else, such as a staging database or another person's sandbox.
  - Deploying to staging at the end is the one exception, for what the deploy itself changes, such as migrations.
- Before each push, run the checks that [[skill:pre-commit-checks]] names, and leave the whole suite to CI, as it says.
- Running tests, the app or a check on this machine needs no approval, so never postpone them.
- For goals in numbers, such as a smaller build, read `references/goal-runs.md` before the first change.
- Deploy only to a staging environment, and only when all of these hold. Postpone any other deploy as a step that needs approval.
  - All the work is done.
  - CI passes on every branch, as [[skill:harnesses]] says for waiting on CI.
  - You have tried the change running on this machine.
- Until the final report, ask the user nothing. Where you would ask, ask an agent instead, sized as `chrisfls-stack:right-size-agents` says for deciding in the user's place. Give it the question, the options and their risks, and follow its answer.
- Postpone each step that needs approval, such as deleting a remote branch, to the end, and keep working.
- Send no message and take no action that notifies people, as `chrisfls-stack:ask-before-notifying` defines them, even if an agent says to. Keep each draft as a postponed step.
- Finish with the work ready for the user to try: running where they can open it, as [[skill:harnesses]] says, or in the staging environment that fits it best.
- End with a report of the decisions agents made and where to try the work. Then list each postponed step, with each draft as `chrisfls-stack:ask-before-notifying` says, ask the user to approve it, and take those they approve.
- Put in the prompt of each subagent or thread you start, since it may not load this skill: autonomous mode is on; do first what needs no approval; leave last, as postponed steps, only what does; decide the rest itself, and report each decision as an agent's.
