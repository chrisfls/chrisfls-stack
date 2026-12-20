# Settle only the names the user chose

## Why

`naming-things` asks agents to mark a name they invent as provisional, so that the user can settle it later. Agents did not count a word that other agents had written as one they invent. "add-on" began as prose in `AGENTS.md`, other agents turned it into a term of art, a spec capability and a script's vocabulary, and an agent then named a new command after it, taking the word from a ticket title. Nobody marked it provisional, so it was never settled. The maintainer had asked for the feature in other words, as a "layer" creator, and now considers "add-on" a provisional name that spread.

## What changes

- `naming-things` says to name a thing with the word the user used for it, even when a text an agent wrote, such as a ticket, a plan or a session summary, uses another word.
- It says that a name built on a word agents wrote is one the agent invents, however widely the word has spread, until the user chooses it.

## Impact

- More names get a `provisional name` marker, and `settle-names` finds them.
- Renaming "add-on" itself is not part of this change.
- To undo it, revert the commit.
