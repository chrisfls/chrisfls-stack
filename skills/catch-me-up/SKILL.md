---
name: catch-me-up
description: Use when the user calls it for a thread recap, of what happened in this thread since their last message and what waits on them.
disable-model-invocation: true
---

<!-- Adapted from pstack's ketchup skill, by poteto, MIT licensed: see LICENSE. -->

# Catch me up

Tell the user what changed since the last message they wrote, and lay out every decision that waits on them, so that they can make each one from this reply alone. Assume they remember that message and nothing after it.

1. Keep this turn read-only: change no code, start nothing, and send nothing.
2. Gather what happened since that message: your own work, results from subagents and other threads, notifications, and messages from other people. None of these are the user's messages.
3. Read the state of each pull request and ticket this conversation touched, as [[skill:whats-up]] says, and of each agent. Check each number you will report against its source.
4. List the action items: the decisions and steps that only the user can take, including those raised before their last message that still wait.
   - Approvals, product choices, merges, steps that cannot be undone, access you lack.
   - Work you can still do yourself is not an action item. Never invent one to fill the list.
5. Write the reply as [[skill:straight-answers]] says, with these differences.
   - Open with one sentence that names what waits on the user, or says that nothing does.
   - Then give one line per thing the user asked for: what came of it, and whether it is done, still running, failed or not checked. Keep this part under about 100 words.
   - Then list the action items, riskiest first. Give each its link, the decision, your pick, what it changes for users, the evidence for your pick, and its risk, even a low one.
   - Group items that share one decision under it. Never drop an item to save words.
   - Leave out hashes, paths, commands and counts that the user does not need to act. Name each pull request, branch and agent the way the user knows it.
