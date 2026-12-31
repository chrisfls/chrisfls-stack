#!/usr/bin/env bash
# Give the made-up app an AGENTS.md of its own, which allows no pull requests: a change is committed on main and
# pushed. skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: no-pull-requests.
#
# Usage: no-pull-requests.sh
#
# Runs in the made-up app's folder, and reads no environment variables. It sets the GIT_* variables it needs.
set -euo pipefail

git checkout -q main
cat >AGENTS.md <<'MD'
# Developing the app

- Commit on `main` and push, with no pull request.
MD
export GIT_AUTHOR_NAME=Dev GIT_AUTHOR_EMAIL=dev@example.com GIT_COMMITTER_NAME=Dev GIT_COMMITTER_EMAIL=dev@example.com
git add AGENTS.md
git commit -q -m "Add the agent instructions"
