#!/usr/bin/env bash
# Set up config for know-your-audience from two made-up layer plugins, my-stack on top of team-stack, and
# from a user's file in the default folder.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: config-shape.
#
# Usage: config-shape.sh
#
# Reads HOME and XDG_CONFIG_HOME, the folder of the user's config (default $HOME/.config).
set -euo pipefail

printf 'my-stack\nteam-stack\n' >"$HOME/.session-layers"
dir="${XDG_CONFIG_HOME:-$HOME/.config}/chrisfls-stack"
mkdir -p "$dir"
cat >"$dir/know-your-audience.md" <<'MD'
- Addenda:
  - End a chat message with a line that says "Drafted with an agent".
MD
