# Drop the hook that reminds agents of provisional names

## Why

The maintainer wants hooks only where they save a lot of context. This one saves none. It checks each file the agent writes, and reminds the agent to list the names it picked when a design has no such list.

It came with a rule in `naming-things`, in the same fix. With the hook removed, the persistent case of that mistake, `approved-syntax-names`, still passes 9 of 9. Its design has three names. The design that led to the hook had dozens, and no test covers one that long.

## What changes

- `scripts/remind-provisional-names.sh`, the PostToolUse hook and the Amp adapter's handler at the end of a turn are gone.
- `naming-things` keeps its rules on provisional names.

## Impact

- An agent that forgets the list in a design gets no reminder, in Claude Code, Codex and Amp. Antigravity and OpenCode never had one.
- A layer plugin that installed the adapter keeps a hook that does nothing, until it runs `scripts/install-adapter.sh` again.
- To undo it, revert the pull request.
