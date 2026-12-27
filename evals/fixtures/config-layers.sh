#!/usr/bin/env bash
# Set up config for the test-only skill changelog-entry from two made-up layer plugins, my-stack on top of
# team-stack, and from a user's file, in a config folder that an environment variable moves.
# Their order comes from what each one's plugin.json depends on, not from the order of their names here.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: config-layers.
#
# Usage: config-layers.sh
#
# Reads HOME.
set -euo pipefail

printf 'my-stack\nteam-stack\n' >"$HOME/.session-layers"
dir="$HOME/notes/skill-config"
printf 'export CHRISFLS_STACK_CONFIG_ROOT="%s"\n' "$dir" >"$HOME/.session-env"
mkdir -p "$dir"
cat >"$dir/changelog-entry.md" <<'MD'
- Addenda:
  - End each change with the short hash of a commit it came from, in parentheses, such as `(1a2b3c4)`.
MD
