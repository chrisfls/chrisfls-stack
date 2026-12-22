## Only the fix tests the range adds

`check` looks only at the fix tests that its range adds, not at every fix test in the tree. The rule binds the pull request or commit that lands a fix, so that is where a missing copy can still be fixed. A check over the whole tree would fail every branch for the four older fix tests that stay uncopied on purpose, and would need a list of exceptions to keep up.

## The prompt links a copy to its test

A copy keeps its test's prompt, so `check` matches the two by prompt, and needs no new field in either file. It ignores whitespace, so that a copy may wrap lines differently, and the run settings that `split_test` writes on top of a prompt, so that a copy may set other turns or tools. Graders may change in the copy, such as a judge replaced by a regex, so `check` does not compare them.

A fix test that checks only the load, with no graders of its own, fits a `## trigger` case better than a behavior case, as `evals/engineering/20261217T0809Z.md` was copied. A fix test with `expect: skip` can only be a `## skip` case, since every behavior case expects the skill to load.

## The range check-sync gives it

`check-sync.sh` runs `check` on the commits not yet pushed, `@{u}..HEAD`, as it does for the change-test check. A fix test pushed before `check-sync.sh` runs passes both checks unseen. Running `check` from `check-sync.sh` over every commit of the branch not yet on the default branch would close that gap for both checks, but it changes what `check-sync.sh` reports on every branch, so this change keeps the range as it is.
