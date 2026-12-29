---
name: resume-work
description: Use when the user asks to continue earlier work, or when starting work on a ticket or request that may have started before, such as a repeated call to ship it.
disable-model-invocation: true
metadata:
  owner: engineering
  index: engineering
  index-trigger: when continuing earlier work, such as on a bare continue
---

# Resume work

Find how far the work got before doing anything, and continue from there instead of starting over.

1. Read every source that can show progress:
   - Branches, local and remote, that name the ticket or the change, with their commits and whether they are pushed, and the worktrees that hold them: `git branch -a`, `git worktree list`.
   - Their pull requests, with their state and the feedback that waits on them, as [[skill:whats-up]] says.
   - The ticket's state, assignee and comments, with the team's issue tracker tools.
   - Earlier agent sessions on the same ticket or branch, found as [[skill:harnesses]] says.
   - The agent's memory and the user's notes, such as daily notes, when a tool can search them.
2. Name the last step that each source shows done.
   - A plan written, a branch pushed or a pull request open.
   - When the sources disagree, trust the newest, and say what each one shows.
3. When you cannot tell where the work stopped, ask the user, with what you found.
4. Tell the user in one line where you resume, and what showed it.
5. Continue from the first step after it: in the skill that sent you here, or, when the user called this one, in the workflow the work was in, such as [[skill:ship-task]].
