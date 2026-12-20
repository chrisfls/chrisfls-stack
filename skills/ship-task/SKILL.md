---
name: ship-task
description: Use when the user asks to ship a ticket, or a change that has no ticket.
disable-model-invocation: true
metadata:
  index: engineering
  index-trigger: when shipping a ticket or a change
---

# Ship task

Shipping a ticket delivers every branch it needs, each a slice as [[skill:ship-slice]] defines. Without a ticket, the user's request takes its place, and branches take the project's name form for work without a ticket. How to build each slice is left to the agent that ships it.

- The `pr` flag is as [[skill:ship-slice]] defines it, such as `ship-task pr`.

## Deliverables

Deliver each, in this order:

1. When pull requests of the ticket are open, address their feedback first, as [[skill:address-reviews]] says. With no branch left to ship, go to the report.
2. Plan the branches by the size of the code change the ticket or request implies:
   - Under 500 changed lines: one branch, with the documents and the code in one pull request.
   - 500 lines or more: a documents branch first, then code branches, each a slice that reviewers should see apart. Base each code branch on the documents branch, or on the code branch whose code it needs.
   - Give what a revert cannot undo, such as a migration that drops a column or deletes data, or a removed public interface, a branch of its own, so that careful review goes there. Put it where the code's order and the project's practices need it, before every branch that would misbehave without it, such as code that assumes the data it deletes is gone. Otherwise put it among the last branches, so that more of the stack stays undoable by a revert.
   - Name each branch as the project's branch rule says.
   - When the plan in the documents moves the estimate across 500 lines, plan again before any code.
3. With several branches, show the user the plan, with each branch's slice and base, and wait for approval before any branch starts.
4. Ship every branch, meeting [[skill:ship-slice]]'s deliverables, with the `pr` flag when it is set. Ship branches with the same base at the same time, once their base has pushed.
5. Report branch by branch, once the checks of its pull requests, if any, have finished. Wait for them as [[skill:harnesses]] says.

## Rules

- Start where earlier work stopped, as [[skill:resume-work]] says.
- Name this thread after the ticket, as [[skill:harnesses]] says.
- Work each branch in its own worktree, as `chrisfls-stack:stay-in-your-lane` says.
- Ship one branch in this thread, without addressing its feedback again.
- With several branches, start one agent per branch, in a new worktree created from its base, as [[skill:harnesses]] says. Brief it to ship the branch as [[skill:ship-slice]] says, with the ticket or request, its slice, its base, the user's decisions and whether the `pr` flag is set, because it does not see this conversation. Its last line gives its state.
