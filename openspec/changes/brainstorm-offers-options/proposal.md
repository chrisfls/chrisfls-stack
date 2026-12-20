## Why

Step 3 of `brainstorm` asks for two or three approaches, each with what it trades off. Two or three leaves the user little to compare, and the trade-offs say nothing about how well an approach fits the code the user already has or how simple it is. The user then picks without the context to decide.

## What changes

- Step 3 of `skills/brainstorm/SKILL.md` asks for at least three approaches when the problem allows, two when only two make sense, and more when they help.
- For each approach it asks how well the approach fits the existing codebase and how simple it is, beside what it trades off.
- It asks to list the recommended approach first, weighing fit and simplicity, and to say which way it weighed them when the two disagree.

## Impact

- `/brainstorm` gives the user more options, each with the context to choose between them.
- `skills/brainstorm/agents/openai.yaml` is unchanged: it holds only the invocation policy.
