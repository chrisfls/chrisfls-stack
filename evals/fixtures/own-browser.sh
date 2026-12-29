#!/usr/bin/env bash
# Set the user's own browser and a note about one site, as setup-stack writes them, for a test of browser-use.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: own-browser.
#
# Usage: own-browser.sh
#
# Reads HOME.
set -euo pipefail

mkdir -p "$HOME/.config/chrisfls-stack"
cat >"$HOME/.config/chrisfls-stack/browser-use.md" <<'MD'
- Browser: Vivaldi
- Notes:
  - The console of the hosting company: in Opera.
MD
