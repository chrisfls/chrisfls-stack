#!/usr/bin/env bash
# Write a user's settings file for the test-only skill changelog-entry, which sets its Voice, as a user who
# chose it would. skill-test.sh runs it after repo.sh for a test whose frontmatter says
# fixture: changelog-voice.
#
# Usage: changelog-voice.sh PLUGIN   (the name of the plugin under test)
#
# Reads HOME and XDG_CONFIG_HOME, the folder of the user's settings (default $HOME/.config).
set -euo pipefail

dir="${XDG_CONFIG_HOME:-$HOME/.config}/${1:?usage: changelog-voice.sh PLUGIN}"
mkdir -p "$dir"
printf -- '- Voice: past tense, one line per change.\n' >"$dir/changelog-entry.md"
