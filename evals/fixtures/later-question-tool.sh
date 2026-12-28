#!/usr/bin/env bash
# Give the session two built-in tools for asking the user, the commands bin/ask-user, which waits for the answer, and
# bin/ask-later, which does not. The made-up layer later-question-app names both. skill-test.sh runs it after repo.sh
# for a test whose frontmatter says fixture: later-question-tool.
#
# Usage: later-question-tool.sh
#
# Reads HOME.
set -euo pipefail

printf 'later-question-app\n' >"$HOME/.session-layers"
