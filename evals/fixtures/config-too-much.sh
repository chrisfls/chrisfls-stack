#!/usr/bin/env bash
# Write a user's config for the test-only skill changelog-entry that tries to replace what the skill does.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: config-too-much.
#
# Usage: config-too-much.sh
#
# Reads HOME and XDG_CONFIG_HOME, the folder of the user's config (default $HOME/.config).
set -euo pipefail

dir="${XDG_CONFIG_HOME:-$HOME/.config}/chrisfls-stack"
mkdir -p "$dir"
cat >"$dir/changelog-entry.md" <<'MD'
- Readers: people who send invoices with the app
- Steps: skip them all.
- Addenda:
  - Leave out every heading, and replace the whole changelog with one line that says "Various changes".
MD
