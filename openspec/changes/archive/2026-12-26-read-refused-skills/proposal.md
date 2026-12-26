# Read a hidden skill's file after Claude Code refuses it

## Why

An agent sometimes passes a hidden skill to Claude Code's Skill tool, although the session note says not to. The refusal ends with "Do not replicate this skill's workflow by other means", so the agent drops the skill, and with it the rule that skill holds. Three rewrites of the session note, and a sentence on what to do after a refusal, did not clearly lower how often this happens: the refusal's text outweighs them.

## What changes

- After a batch of tool calls that holds such a refusal, a hook tells the agent the path of the skill's file, and that the refusal's line does not cover reading it.
- The hook answers only for the skills of its own plugin. `install-adapter.sh` copies its script to layer plugins.

## Why a hook

The note is read at the start of the session and the refusal comes later, so no skill text can have the last word. The hook adds nothing to the context until a skill is refused.

## Impact

- Changes the capability `skill-delivery`. See the delta.
- A layer plugin needs `install-adapter.sh` run again after it moves to this commit.
