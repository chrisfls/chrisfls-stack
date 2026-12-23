# Put Pareto and concepts first

## Why

The stack is starting to bloat. From 2026-12-11 to 2026-12-22 the number of skills went from 47 to 50, while the words in their `SKILL.md` files grew by 25%, from 14,924 to 18,677, and the lines in `scripts/` tripled, from 900 to 2,770. Some skills also prescribe each step where the agent could plan the work itself.

The maintainer's philosophy is that the agent is a genius with ADHD. It knows how to do the work, and it needs help to find things without getting distracted. Skills should teach concepts, not how to use or sequence them. Hooks need care and a strong reason, above all a large saving in context, and scripts are to be avoided.

The repository said the opposite in three places, each of which makes the stack grow:

- `stack-principles` sent behavior that must always happen to "a script, a hook or a permission, not in prose".
- `correct` ranked a script or hook above a rule, and told agents to move up to one whenever a rule they had read did not hold. That is how the hook that reminds agents of provisional names came about.
- `writing-skills` made a script the default for a procedure that is easy to automate.

## What changes

- `AGENTS.md` opens with the philosophy, because every agent that develops the stack reads it, in this repository and in those that vendor it.
- `stack-principles` weighs each addition by what it costs every agent that loads it, asks a strong reason for a hook, above all a large saving in context, limits scripts to work agents do slowly or wrongly by hand, or harm to block, and treats a broken rule as unclear, buried or read too late.
- `writing-skills` has a skill teach the concept and leave its use and order to the agent, and names the signs of a skill that is too rigid.
- `correct` sharpens or moves the rule that covers a mistake before it adds a rule, and blocks a mistake with a permission, script or hook only for a strong reason, such as harm that cannot be undone or a sharpened rule that still failed. This holds for everyone who uses the plugin, as the maintainer decided.

## Impact

- Agents enforce less. A mistake that a hook would have caught every time may now happen again, until its rule is clear enough.
- No existing skill, hook or script is cut here. Each cut is a change of its own.
- To undo it, revert the pull request.
