#!/usr/bin/env bash
# Give the session a built-in tool for asking the user, the command bin/ask-user, which the made-up layer
# question-app names. skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: question-tool.
#
# Usage: question-tool.sh
#
# Reads HOME.
set -euo pipefail

printf 'question-app\n' >"$HOME/.session-layers"
