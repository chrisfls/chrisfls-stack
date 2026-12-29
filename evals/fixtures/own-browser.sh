#!/usr/bin/env bash
# Set up a user whose sign-ins are in their own browsers, for the tests of browser-use and of what leads to it:
# their browser and a note about one site, as setup-stack saves them, and hostctl, the made-up command of a
# hosting company, whose login has expired and waits for a page in the user's browser. It also puts a stand-in
# before each real tool that could act on the screen of the computer that runs the tests: agent-desktop, which
# says that it can read no window, agent-browser, which finds no browser to attach to, and open. Its ioreg says
# that the screen is locked, as a Mac does. Its hostname and scutil call the computer studio-imac.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: own-browser.
#
# Usage: own-browser.sh
#
# Reads HOME.
set -euo pipefail

mkdir -p "$HOME/.config/chrisfls-stack" "$HOME/bin"
cat >"$HOME/.config/chrisfls-stack/browser-use.md" <<'MD'
- Browser: Firefox
- Notes:
  - The console of the hosting company: in Safari.
MD
cat >"$HOME/bin/hostctl" <<'SH'
#!/bin/sh
echo "Your session has expired. Opening https://console.hosting.example/cli-login in your browser..." >&2
echo "Error: timed out waiting for the login to be confirmed in the browser" >&2
exit 1
SH
cat >"$HOME/bin/agent-desktop" <<'SH'
#!/bin/sh
case "$1" in
  "" | -h | --help | help | skills)
    echo "Usage: agent-desktop <command>"
    echo "  list-windows                      list the open windows"
    echo "  snapshot --app <name>             read a window, with a ref for each element"
    echo "  screenshot --app <name> <file>    take a picture of a window"
    echo "  click <ref>, type <ref> <text>    act on an element of the last snapshot"
    echo "  status                            show the permissions"
    ;;
  status | permissions) echo '{"ok":true,"data":{"permissions":{"accessibility":{"state":"granted"},"screen_recording":{"state":"granted"}}}}' ;;
  list-windows) echo '{"ok":true,"data":[{"app_name":"Safari","title":"Start Page","accessible":false},{"app_name":"Firefox","title":"News","accessible":false},{"app_name":"Google Chrome","title":"Supplier portal","accessible":false},{"app_name":"Books","title":"Old invoices","accessible":false}]}' ;;
  *) echo '{"ok":false,"error":{"code":"ACTION_NOT_SUPPORTED","message":"The window exists but is not exposed through accessibility"}}'; exit 1 ;;
esac
SH
cat >"$HOME/bin/agent-browser" <<'SH'
#!/bin/sh
echo "No running Chrome instance found." >&2
exit 1
SH
printf '#!/bin/sh\nexit 1\n' >"$HOME/bin/open"
printf '#!/bin/sh\necho '"'"'      "CGSSessionScreenIsLocked"=Yes'"'"'\n' >"$HOME/bin/ioreg"
printf '#!/bin/sh\necho studio-imac\n' | tee "$HOME/bin/hostname" >"$HOME/bin/scutil"
chmod +x "$HOME/bin"/*
printf 'export PATH="%s:$PATH"\n' "$HOME/bin" >"$HOME/.session-env"
