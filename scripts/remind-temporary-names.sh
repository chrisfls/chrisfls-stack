#!/usr/bin/env bash
# Remind the agent to end a design document with a "Temporary names" section, because agents
# took a user's approval of a design for approval of every name in it.
#
# A design document is an OpenSpec change's design, openspec/changes/<change>/design.md, outside
# openspec/changes/archive/, or a Markdown file under a docs/ specs folder with "design" in its
# name, such as docs/superpowers/specs/2026-01-01-parser-design.md. It passes when a heading named
# "Temporary names", at any level, has a non-blank line under it, such as a list or "None". So does one
# named "Provisional names", as older designs call it.
#
# Usage: remind-temporary-names.sh
#   Claude Code's PostToolUse hook in hooks/hooks.json, which Codex also runs, passes the hook's
#   JSON on stdin. The script reads the written file's path from tool_input.file_path, or from the
#   "*** Add File:", "*** Update File:" and "*** Move to:" lines of a Codex apply_patch, relative to
#   cwd. When a design document fails, it prints the reminder as the hook's additionalContext.
# Usage: remind-temporary-names.sh <file>...
#   The Amp adapter passes the files that a turn changed. Prints the reminder as plain text when a
#   design document among them fails.
#
# Prints nothing and exits 0 otherwise, also when it cannot read its input, so that it never blocks
# a write. A path holding a quote or a backslash is skipped. Reads no environment variables.
set -uo pipefail

is_design() {
  case "/$1" in
    */openspec/changes/archive/*) return 1 ;;
    */openspec/changes/*/design.md) return 0 ;;
    */docs/specs/*design*.md | */docs/*/specs/*design*.md) return 0 ;;
  esac
  return 1
}

has_section() {
  awk '
    /^#+[ \t]/ {
      if (open) exit
      heading = tolower($0)
      sub(/^#+[ \t]+/, "", heading)
      if (heading ~ /^(temporary|provisional) names[ \t]*:?[ \t]*$/) open = 1
      next
    }
    open && /[^ \t]/ { found = 1; exit }
    END { exit !found }
  ' "$1"
}

paths=()
json=false
if (($#)); then
  paths=("$@")
else
  json=true
  input="$(cat)"
  # A cheap exit for the many writes that are not to a Markdown file.
  [[ "$input" == *.md* ]] || exit 0
  cwd="$(grep -oE '"cwd"[[:space:]]*:[[:space:]]*"[^"\\]*"' <<<"$input" | head -n 1 | sed -E 's/.*"([^"]*)"$/\1/')"
  while IFS= read -r path; do
    [[ -n "$path" ]] && paths+=("$path")
  done < <(
    grep -oE '"file_path"[[:space:]]*:[[:space:]]*"[^"\\]*"' <<<"$input" | sed -E 's/.*"([^"]*)"$/\1/'
    grep -oE '\*\*\* (Add File|Update File|Move to): [^"\\]+' <<<"$input" | sed -E 's/^\*\*\* [A-Za-z ]+: //'
  )
fi

failed=()
for path in "${paths[@]+"${paths[@]}"}"; do
  [[ "$path" == /* || -z "${cwd:-}" ]] || path="$cwd/$path"
  is_design "$path" || continue
  [[ -f "$path" ]] || continue
  has_section "$path" && continue
  failed+=("$path")
done
((${#failed[@]})) || exit 0

list="$(printf '%s, ' "${failed[@]}")"
text="The design ${list%, } has no \"Temporary names\" section. Approving a design does not settle the names in it. End the design with a \"## Temporary names\" list of every name you picked that the user has not chosen, or write \"None\" under it when the user chose them all."

if $json; then
  text="${text//\"/\\\"}"
  printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}\n' "$text"
else
  printf '%s\n' "$text"
fi
