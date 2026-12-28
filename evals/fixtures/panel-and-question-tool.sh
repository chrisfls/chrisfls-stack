#!/usr/bin/env bash
# Set up the made-up panel of panel.sh, and the built-in tool for asking the user of question-tool.sh. skill-test.sh
# runs it after repo.sh for a test whose frontmatter says fixture: panel-and-question-tool.
#
# Usage: panel-and-question-tool.sh
#
# Reads HOME.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$here/panel.sh"
"$here/question-tool.sh"
