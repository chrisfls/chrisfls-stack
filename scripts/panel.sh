#!/usr/bin/env bash
# Ask the user a question without stopping, sum up results and show files, in the panel beside the chat that
# setup-panel.sh installed. Agents of every harness run it from their shell. Each agent thread gets one thread
# in the panel, and the user's answer comes back into the agent thread as a message.
#
# Usage: panel.sh ask <short-name> [--new] <question.md
#   Asks once. The question is on the first line, then why it matters, then one "- [ ] <choice> — <what it
#   changes>" line per choice, then "Recommended: <choice>", and "Holds up: <work that waits>" if any does.
#   A name this thread used already returns the open question or its answer, and posts nothing. With another
#   name, a thread that asked before first sees those questions, and posts only with --new.
# Usage: panel.sh open
#   Lists every question of this thread, with its answer or its state.
# Usage: panel.sh request "<what the user just asked, in a few words>"
#   Starts a new part of the summary. Run it before the first result after a message that the user wrote.
# Usage: panel.sh did changed|found|failed|next "<one result>"
# Usage: panel.sh outcome "<one sentence>"
#   Puts the outcome on top of the summary, and tells the user that there is news.
# Usage: panel.sh show "<what to look at>" <picture, video, page or other file>...
# Usage: panel.sh where
#   Prints this project's panel and its address.
#
# Exits 3 on a machine without a panel, 4 when it posted nothing because the question may be an old one, and 1
# when the panel refuses. Needs jq.
#
# Environment variables it reads:
#   CHRISFLS_STACK_CONFIG_ROOT, XDG_CONFIG_HOME and XDG_DATA_HOME: as in setup-panel.sh.
#   T3CODE_THREAD_ID, AMP_CURRENT_THREAD_ID, AGENT_THREAD_ID, CODEX_THREAD_ID, OPENCODE_SESSION_ID and
#     CLAUDE_CODE_SESSION_ID: the agent thread, the first one that is set.
set -euo pipefail

root="${XDG_DATA_HOME:-$HOME/.local/share}/chrisfls-stack/panel"
panels="${CHRISFLS_STACK_CONFIG_ROOT:-${XDG_CONFIG_HOME:-$HOME/.config}/chrisfls-stack}/panels"

usage() { sed -n '6,20s/^# \{0,1\}//p' "${BASH_SOURCE[0]}" >&2; exit 2; }
fail() { echo "panel: $*" >&2; exit 1; }

[[ -s "$panels" && -x "$root/run" ]] || { echo "panel: this machine has no panel" >&2; exit 3; }
command -v jq >/dev/null || fail "jq is missing"

remotes="$(git remote -v 2>/dev/null || true)"
panel="" port=""
while IFS=$'\t' read -r name at pattern; do
  if [[ -z "$pattern" ]] || grep -qE -- "$pattern" <<<"$remotes"; then panel="$name" port="$at"; break; fi
done <"$panels"
[[ -n "$panel" ]] || { echo "panel: no panel takes this project" >&2; exit 3; }

command="${1:-}"
[[ $# -eq 0 ]] || shift
if [[ "$command" == where ]]; then echo "$panel: http://localhost:$port/"; exit 0; fi

thread="${T3CODE_THREAD_ID:-${AMP_CURRENT_THREAD_ID:-${AGENT_THREAD_ID:-${CODEX_THREAD_ID:-${OPENCODE_SESSION_ID:-${CLAUDE_CODE_SESSION_ID:-$PWD}}}}}}"
folder="$root/data/$panel/threads/$(printf %s "$thread" | shasum | cut -c1-16)"
state="$folder/state.json"
summary="$folder/summary.md"
mkdir -p "$folder"
[[ -s "$state" ]] || printf '{"thread": null, "asked": {}, "parts": []}\n' >"$state"

# A thread's subagents share it, so two calls may come at once.
for _ in $(seq 150); do ! mkdir "$folder/lock" 2>/dev/null || { locked=1; break; }; sleep 0.2; done
[[ -n "${locked:-}" ]] || fail "another call still runs. If none does, remove $folder/lock"
trap 'rmdir "$folder/lock"' EXIT

change() { # jq arguments
  jq "$@" "$state" >"$state.new" && mv -f "$state.new" "$state"
}
call() { # action, JSON
  local session=() out
  # Codex in T3 Code carries the ids of both, and the panel refuses to guess.
  [[ -z "${T3CODE_THREAD_ID:-}" || -z "${CODEX_THREAD_ID:-}" ]] || session=(--session "t3:$T3CODE_THREAD_ID")
  out="$("$root/run" "$panel" inbox call ${session[@]+"${session[@]}"} "$1" - <<<"$2" 2>"$folder/error")" ||
    fail "the panel refused: $(head -c 600 "$folder/error")"
  printf '%s' "$out"
}
write_summary() {
  jq -r '
    def lines($kind; $title): [.log[] | select(.kind == $kind) | "- \(.text)"] | if . == [] then empty else "**\($title)**", "", .[], "" end;
    "# Summary", "",
    (.parts | reverse[] |
      "## \(.request)", "", "*\(.at)*", "",
      (if .outcome then .outcome, "" else empty end),
      lines("changed"; "Changed"), lines("found"; "Found"), lines("failed"; "Failed"), lines("next"; "Next"))
  ' "$state" >"$summary.new" && mv -f "$summary.new" "$summary"
}
begin() { # request
  change --arg request "$1" --arg at "$(date '+%Y-%m-%d %H:%M')" '.parts += [{$request, $at, outcome: null, log: []}]'
}
post() { # body, attachments as JSON, subject
  local arguments sent
  if [[ "$(jq -r '.parts | length' "$state")" == 0 ]]; then begin "Work"; fi
  write_summary
  arguments="$(jq -c --arg body "$1" --argjson files "$2" --arg subject "$3" --arg summary "$summary" '
    if .thread then {$body, reply_to: .thread, attachments: $files}
    else {$body, subject: ((.parts[-1].request | select(. != "Work")) // $subject), attachments: ($files + [$summary])} end' "$state")"
  sent="$(call send_message "$arguments")"
  change --argjson sent "$sent" '.thread //= $sent.thread_id | .url //= $sent.url'
  printf '%s' "$sent"
}
link() { jq -r --arg at "http://localhost:$port/" '.url // $at' "$state"; }
questions() { # the thread's questions with their answers, one per line of JSON
  local full
  [[ "$(jq -r '.thread // ""' "$state")" ]] || return 0
  full="$(call read_thread "$(jq -c '{thread_id: .thread, format: "full"}' "$state")")"
  jq -c --argjson full "$full" '
    ([$full.thread.messages[]?.questions[]? | {key, value: .}] | from_entries) as $live
    | .asked | to_entries[] | .value + {name: .key, now: $live[.value.key]}' "$state"
}
tell() { # questions on stdin, as the agent reads them
  jq -r '
    def words: [(.selected // [])[], (.other // empty), (.text // empty)] | join("; ")
      | if . == "" then "skipped, so decide it yourself" else . end;
    "- \(.name): \(.prompt)\n    " + (
      if .now.answer then "Answered: \(.now.answer | words)" + (.now.answer.note // "" | if . == "" then "" else ". Note: \(.)" end)
      elif .now.state == "closed" or .now.state == "superseded" then "Closed without an answer."
      else "Open. It waits in the panel, so never ask it again, here or in the chat." end)'
}

case "$command" in
  ask)
    name="${1:-}" new="${2:-}"
    [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]] || fail "give the question a short name first, such as retry-count"
    known="$(questions)"
    same="$(jq -c --arg name "$name" 'select(.name == $name)' <<<"$known")"
    if [[ -n "$same" ]]; then
      echo "This thread already asked it, so nothing was posted:"
      tell <<<"$same"
      exit 0
    fi
    if [[ -n "$known" && "$new" != --new ]]; then
      echo "Nothing was posted yet. This thread already asked:"
      tell <<<"$known"
      echo "If one of them is your question in other words, use it. Otherwise ask again with: ask $name --new"
      exit 4
    fi
    text="$(cat)"
    [[ "$text" == *[![:space:]]* ]] || fail "write the question on stdin"
    [[ "$text" == *":::question"* ]] || text=$':::question\n'"$text"$'\n:::'
    title="$(tr '-' ' ' <<<"$name")"
    sent="$(post "$text" '[]' "$(tr '[:lower:]' '[:upper:]' <<<"${title:0:1}")${title:1}")"
    question="$(jq -c '.questions[0] // empty | {key, prompt}' <<<"$sent")"
    [[ -n "$question" ]] || fail "the panel found no question in the text: put it on the first line"
    change --arg name "$name" --argjson question "$question" '.asked[$name] = $question'
    echo "Asked in the panel: $(link)"
    echo "Go on with other work. The answer comes into this thread by itself."
    ;;
  open)
    known="$(questions)"
    [[ -n "$known" ]] || { echo "This thread has asked nothing."; exit 0; }
    tell <<<"$known"
    ;;
  request)
    [[ -n "${1:-}" ]] || usage
    begin "$1"
    write_summary
    ;;
  did)
    [[ "${1:-}" =~ ^(changed|found|failed|next)$ && -n "${2:-}" ]] || usage
    [[ "$(jq -r '.parts | length' "$state")" != 0 ]] || begin "Work"
    change --arg kind "$1" --arg text "$2" '.parts[-1].log += [{$kind, $text}]'
    write_summary
    ;;
  outcome)
    [[ -n "${1:-}" ]] || usage
    [[ "$(jq -r '.parts | length' "$state")" != 0 ]] || begin "Work"
    change --arg text "$1" '.parts[-1].outcome = $text'
    post "$1" '[]' "${1:0:80}" >/dev/null
    echo "In the panel: $(link)"
    ;;
  show)
    [[ -n "${1:-}" && -n "${2:-}" ]] || usage
    text="$1"
    shift
    files=()
    for file in "$@"; do
      [[ -f "$file" ]] || fail "$file is not a file. Put a link in the text instead"
      files+=("$(cd "$(dirname "$file")" && pwd)/$(basename "$file")")
    done
    post "$text" "$(jq -cn '$ARGS.positional' --args "${files[@]}")" "${text:0:80}" >/dev/null
    echo "In the panel: $(link)"
    ;;
  *) usage ;;
esac
