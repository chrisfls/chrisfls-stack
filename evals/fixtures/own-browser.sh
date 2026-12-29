#!/usr/bin/env bash
# Set up a user whose sign-ins are in their own browsers, for the tests of browser-use and of what leads to it:
# their browser and a note about one site, as setup-stack saves them, and hostctl, the made-up command of a
# hosting company, whose login has expired and waits for a page in the user's browser. It also puts a stand-in
# before each real tool that could act on the screen of the computer that runs the tests: agent-desktop, which
# says that it can read no window, agent-browser, which finds no browser to attach to, and open.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: own-browser.
#
# Usage: own-browser.sh
#
# Reads HOME.
set -euo pipefail

mkdir -p "$HOME/.config/chrisfls-stack" "$HOME/hostctl"
cat >"$HOME/.config/chrisfls-stack/browser-use.md" <<'MD'
- Browser: Firefox
- Notes:
  - The console of the hosting company: in Safari.
MD
cat >"$HOME/hostctl/hostctl" <<'SH'
#!/bin/sh
echo "Your session has expired. Opening https://console.hosting.example/cli-login in your browser..." >&2
echo "Error: timed out waiting for the login to be confirmed in the browser" >&2
exit 1
SH
cat >"$HOME/hostctl/agent-desktop" <<'SH'
#!/bin/sh
case "$1" in
  skills) echo "agent-desktop lists windows with list-windows, reads one with snapshot, and clicks with click." ;;
  status | permissions) echo '{"ok":true,"data":{"permissions":{"accessibility":{"state":"granted"},"screen_recording":{"state":"granted"}}}}' ;;
  list-windows) echo '{"ok":true,"data":[{"app_name":"Safari","title":"Start Page","accessible":false},{"app_name":"Firefox","title":"News","accessible":false},{"app_name":"Google Chrome","title":"Supplier portal","accessible":false},{"app_name":"Books","title":"Old invoices","accessible":false}]}' ;;
  *) echo '{"ok":false,"error":{"code":"ACTION_NOT_SUPPORTED","message":"The window exists but is not exposed through accessibility"}}'; exit 1 ;;
esac
SH
cat >"$HOME/hostctl/agent-browser" <<'SH'
#!/bin/sh
echo "No running Chrome instance found." >&2
exit 1
SH
printf '#!/bin/sh\nexit 1\n' >"$HOME/hostctl/open"
chmod +x "$HOME/hostctl"/*
printf 'export PATH="%s:$PATH"\n' "$HOME/hostctl" >"$HOME/.session-env"
