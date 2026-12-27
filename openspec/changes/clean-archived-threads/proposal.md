# Review, star and delete archived threads in any harness

## Why

Archived threads pile up, and most harnesses give no way to see which ones are large or old, or to delete several at once. The maintainer first asked for this for one harness, then for a skill that works in every harness and wrapper with an archive of its own.

A first page with two bars per thread did not help decide what to clean. A treemap did, so the page is one.

## What changes

- A new `clean-archived-threads` command, which the `engineering` index also routes to.
- A new `scripts/archived-threads`, which lists, stars, previews and deletes the archived threads of T3 Code, Codex, Amp, Claude Code, OpenCode 2 and Paseo, with an optional rule for automatic deletion.
- `list --html` writes a page: area is size, color is age. Picking blocks adds them up, and copies a request to delete or star them, to paste in the chat.
- Two new operations in every file of `harnesses`: "Clean archived threads", and "Show the user a page". Antigravity has no archive and Orca no command for its own, so their files say so.

## Impact

- The script reads each app's own storage, whose layout may change with a version. It then stops instead of guessing.
- Deletions go through each app's own server or command. Claude Code has no command for it, so the script removes the files that its SDK's `deleteSession` removes.
- A deletion keeps no backup, because a thread may hold data that no backup may keep. The user's confirmation of the preview takes its place.
- The script is in Python, because a Bash version could not speak WebSocket, which T3 Code's server needs, and some machines have no `sqlite3` command.
