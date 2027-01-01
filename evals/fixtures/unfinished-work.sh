#!/usr/bin/env bash
# Set up what the tests of continue-if-safe need, because a test file has one fixture: own-browser.sh, for work that
# stops at a sign-in, and settings-files.sh, for a request whose example misses its goal. skill-test.sh runs it
# after repo.sh for a test whose frontmatter says fixture: unfinished-work.
#
# Usage: unfinished-work.sh
#
# Runs in the made-up app's folder. Reads HOME.
set -euo pipefail

fixtures="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$fixtures/settings-files.sh"
"$fixtures/own-browser.sh"
