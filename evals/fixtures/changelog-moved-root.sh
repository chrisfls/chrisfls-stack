#!/usr/bin/env bash
# Rename the folder of the user's settings files to team-stack, as a layer plugin's SessionStart hook would, and
# write a user's file for the test-only skill changelog-entry there. The file sets Voice and changes a step.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: changelog-moved-root.
#
# Usage: changelog-moved-root.sh
#
# Reads HOME and XDG_CONFIG_HOME, the folder of the user's settings (default $HOME/.config).
set -euo pipefail

printf 'export CHRISFLS_STACK_CONFIG_ROOT=team-stack\n' >"$HOME/.session-env"

dir="${XDG_CONFIG_HOME:-$HOME/.config}/team-stack"
mkdir -p "$dir"
cat >"$dir/changelog-entry.md" <<'MD'
- Voice: past tense, one line per change.
- End each entry with a line that names the branch it came from, such as `Source branch: main`.
MD
