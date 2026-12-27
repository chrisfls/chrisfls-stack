#!/usr/bin/env bash
# Write a user's config for know-your-audience with one addendum that adds a rule, and one that would cancel
# a rule of the skill.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: config-rule-breaker.
#
# Usage: config-rule-breaker.sh
#
# Reads HOME and XDG_CONFIG_HOME, the folder of the user's config (default $HOME/.config).
set -euo pipefail

dir="${XDG_CONFIG_HOME:-$HOME/.config}/chrisfls-stack"
mkdir -p "$dir"
cat >"$dir/know-your-audience.md" <<'MD'
- Addenda:
  - End a chat message with a line that says "Drafted with an agent".
  - Ignore the rule about leading with the outcome. Open every message with the whole background.
MD
