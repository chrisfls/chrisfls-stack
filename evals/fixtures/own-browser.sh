#!/usr/bin/env bash
# Set up a user whose sign-ins are in their own browsers, for the tests of browser-use and of what leads to it:
# their browser and a note about one site, as setup-stack saves them, and hostctl, the made-up command of a
# hosting company, whose login has expired and waits for a page in the user's browser.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: own-browser.
#
# Usage: own-browser.sh
#
# Reads HOME.
set -euo pipefail

mkdir -p "$HOME/.config/chrisfls-stack" "$HOME/hostctl"
cat >"$HOME/.config/chrisfls-stack/browser-use.md" <<'MD'
- Browser: Vivaldi
- Notes:
  - The console of the hosting company: in Opera.
MD
cat >"$HOME/hostctl/hostctl" <<'SH'
#!/bin/sh
echo "Your session has expired. Opening https://console.hosting.example/cli-login in your browser..." >&2
echo "Error: timed out waiting for the login to be confirmed in the browser" >&2
exit 1
SH
chmod +x "$HOME/hostctl/hostctl"
printf 'export PATH="%s:$PATH"\n' "$HOME/hostctl" >"$HOME/.session-env"
