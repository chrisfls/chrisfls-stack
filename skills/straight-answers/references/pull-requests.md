# Replies about a pull request

- Describe a pull request from its `gh pr diff` and its `gh pr view --json author,mergeStateStatus,statusCheckRollup`, not from local branches or memory. Say if it conflicts, or if checks failed or are missing.
- When a pull request conflicts and its author is the user, whose login `gh api user --jq .login` prints, fix the conflicts in a temporary worktree and push, even if the user only asked about the pull request. Ask only if the user must choose between the two sides.
