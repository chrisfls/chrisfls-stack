# Let skill tests write to their repository on Linux

## Why

On Linux, no skill test could commit, fetch, push or write a file with Bash. `behavior-fix-owned-conflicts` of `straight-answers`, whose agent must push, passed 0 of 12 runs there and 3 of 3 on a Mac.

`claude plugin eval` denies the agent's Bash all writes to `/tmp`, `/var/tmp` and `/dev/shm`, and makes each run's folder in the temporary folder, which is normally `/tmp`. On Linux the denied folder wins over the run's folder inside it. A Mac lets the run's folder through. It is a [known bug of Claude Code](https://github.com/anthropics/claude-code/issues/119349), present in 2.1.337, 2.1.351 and 2.1.358.

Such a test fails at the merge base too, so `skill-test.sh` called it "same", and hid any real regression in it.

## What changes

- On Linux, `skill-test.sh run` puts its temporary folder, with the runs' folders inside it, in the user's cache, `~/.cache` or `$XDG_CACHE_HOME`.
- On Linux, the fixture repository ignores untracked files at its root whose name starts with a dot. Once the folder is writable, the sandbox puts placeholders there, such as `.bashrc`. `git status` listed them, and `git add -A` failed on them.
- It warns when that folder is in one of the three denied places too, such as in a container whose home is in `/tmp`.

## Impact

- Capability `skill-tests`: one requirement added.
- Nothing changes on a Mac.
- On Linux, `TMPDIR` no longer sets where a run puts its files. `XDG_CACHE_HOME` does.
- On Linux, `git add` refuses a new file such as `.editorconfig` at the root of the fixture without `-f`. No test makes one.
- Earlier results from Linux of tests that write with Bash say nothing about their skills.
