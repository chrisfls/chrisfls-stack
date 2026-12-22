# Map teams

## Why

A skill that knows a company's teams and people is useful at any company, but its content is one company's data. Shipping it shares data that others should not get, and it goes stale with every team change. The maintainer decided to ship the method instead, so that each user builds the skill from their own access.

## What changes

- A new command, `map-teams`, reads the user's issue tracker, Git host, `CODEOWNERS` and project or chat tool, and writes a team map, a people directory, or both, into a plugin of the user's own.
- Running it again refreshes a skill it wrote, and keeps the lines the user added.
- It collects a fixed list of fields, and leaves out HR and private details.

One command writes both skills, because they share their sources, refresh and privacy rules.

## Impact

- New: `skills/map-teams/`, its change test, and a row in the `README.md` catalog.
- `create-layer-plugin` gains one line that offers the new command.
- The command is hidden from the model, so it adds nothing to the idle context.
