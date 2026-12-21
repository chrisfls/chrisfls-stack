# Tasks

## 1. Range

- [x] 1.1 In `scripts/check-sync.sh`, give `skill-test.sh check` the range `<origin default>..HEAD` off the default branch, `@{u}..HEAD` on it, and run it on a branch with no upstream too. Say so in the header.
- [x] 1.2 Run it in a sandbox with local bare repositories whose default branch is `master`, then `main`: a feature branch with no upstream, the same branch pushed, and the default branch with an unpushed and then a pushed skill change. Run the old script on the pushed feature branch to show the gap.
- [x] 1.3 Run it on a layer plugin that vendors this one, with each repository checked against its own default branch.
