#!/usr/bin/env bash
# Check that the context cost a plugin's README.md states was measured on what the plugin loads now.
#
# What a Claude Code session pays for is the frontmatter of the listed skills, which makes the skill
# list, and the output of scripts/session-context.sh, which the SessionStart hook adds. The check counts
# their characters, plus the SessionStart entries of hooks/hooks.json, so that a new hook that adds text to
# every session counts too. No session pays for the file's other hooks. The README records the count its
# figure was measured at, on a line of its own:
#   <!-- context-cost: <characters> characters -->
# The check fails when the count moved by more than 100 characters, about 25 tokens, from that record,
# because the figure may then be wrong. A README without that line passes.
#
# Usage: check-context-cost.sh [plugin root]
#   Prints the problem and exits 1 when the count moved, 0 otherwise.
# Usage: check-context-cost.sh --approve <tokens> [plugin root]
#   After you measure the cost, as docs/Context-cost.md says, writes <tokens>, such as
#   1,100, into the README's "about <tokens> input tokens" and records the current count. Exits 1 when
#   the README has no record line or not exactly one such figure. When the README sets a budget, on a
#   line of its own, it refuses a figure above it and changes nothing:
#     <!-- context-budget: <tokens> tokens -->
#
# The plugin root defaults to the current directory.
# Needs jq when the plugin has hooks/hooks.json.
# Reads no environment variables.
set -uo pipefail

slack=100
tokens=""
if [[ "${1:-}" == --approve ]]; then
  tokens="${2:?usage: check-context-cost.sh --approve <tokens> [plugin root]}"
  [[ "$tokens" =~ ^[0-9][0-9,]*$ ]] || { echo "check-context-cost: $tokens is not a number of tokens, such as 1,100" >&2; exit 2; }
  root="${3:-.}"
else
  [[ "${1:-}" == -* ]] && { echo "check-context-cost: unknown option $1" >&2; exit 2; }
  root="${1:-.}"
fi
root="$(cd "$root" && pwd)"
readme="$root/README.md"
record='^<!-- context-cost: [0-9]+ characters -->$'
figure='about [0-9][0-9,]* input tokens'

[[ -f "$readme" ]] && grep -Eq "$record" "$readme" || {
  [[ -z "$tokens" ]] && exit 0
  echo "check-context-cost: README.md has no line <!-- context-cost: <characters> characters -->; add one after the figure" >&2
  exit 1
}

# The text the session pays for. LC_ALL=C keeps skills.sh's order the same on every machine, and
# <root> stands for the install path, which differs between machines.
cost_text() {
  local skills folder
  skills="$(LC_ALL=C "$root/scripts/skills.sh")" || return 1
  while IFS=$'\t' read -r _ visibility _ folder; do
    [[ "$visibility" == listed ]] || continue
    # The frontmatter, without its metadata block, which the skill list leaves out.
    awk 'NR == 1 { next } /^---$/ { exit } /^metadata:/ { m = 1; next } m && /^[^ ]/ { m = 0 } !m' "$root/$folder/SKILL.md"
  done <<<"$skills"
  if [[ -x "$root/scripts/session-context.sh" ]]; then
    # Without the panel that this machine may have, which adds a line only here.
    CHRISFLS_STACK_CONFIG_ROOT=/nonexistent LC_ALL=C "$root/scripts/session-context.sh" | sed "s|$root|<root>|g"
  fi
  if [[ -f "$root/hooks/hooks.json" ]]; then
    jq -c '.hooks.SessionStart // empty' "$root/hooks/hooks.json" || return 1
  fi
  return 0
}

text="$(cost_text)" || { echo "check-context-cost: could not count what $root loads" >&2; exit 1; }
count="$(printf '%s' "$text" | wc -m | tr -d ' ')"
recorded="$(sed -nE 's/^<!-- context-cost: ([0-9]+) characters -->$/\1/p' "$readme" | head -n 1)"

if [[ -n "$tokens" ]]; then
  budget="$(sed -nE 's/^<!-- context-budget: ([0-9][0-9,]*) tokens -->$/\1/p' "$readme" | head -n 1)"
  if [[ -n "$budget" ]] && ((10#${tokens//,/} > 10#${budget//,/})); then
    echo "check-context-cost: $tokens input tokens is over the budget of $budget that README.md sets. Hide a listed skill or shorten a description, then measure again. Raise the budget only when the maintainer agrees." >&2
    exit 1
  fi
  matches="$(grep -oE "$figure" "$readme" | wc -l | tr -d ' ')"
  if [[ "$matches" != 1 ]]; then
    echo "check-context-cost: README.md has $matches figures of the form \"$figure\"; it needs exactly one" >&2
    exit 1
  fi
  tmp="$(mktemp)"
  sed -E "s/$figure/about $tokens input tokens/; s/^<!-- context-cost: [0-9]+ characters -->$/<!-- context-cost: $count characters -->/" "$readme" >"$tmp" && mv "$tmp" "$readme"
  echo "check-context-cost: README.md now says about $tokens input tokens, measured at $count characters. Update the table of docs/Context-cost.md with the parts you measured, and its Claude Code version and date."
  exit 0
fi

diff=$((count - recorded))
if ((diff > slack || -diff > slack)); then
  stated="$(grep -oE "$figure" "$readme" | head -n 1)"
  echo "README.md: the skill list, session context and session-start hooks are now $count characters, $diff from the $recorded its context cost was measured at, so \"${stated:-its figure}\" may be wrong. Measure the cost as docs/Context-cost.md says, run scripts/check-context-cost.sh --approve <tokens>, and update that page's table."
  exit 1
fi
exit 0
