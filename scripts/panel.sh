#!/usr/bin/env bash
# Ask the user a question without stopping, sum up results and show files, in the panel beside the chat that
# setup-panel.sh installed. Agents of every harness run it from their shell. Each agent thread gets one thread
# in the panel, and the user's answer comes back into the agent thread as a message. On a cloud machine, such as an
# Amp orb, it reaches the panel on the user's computer through the relay of the panel's maker, end-to-end encrypted.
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
# Usage: panel.sh watch
#   Puts what the user replies in the panels of this computer into the Amp threads that asked, wherever they run, for
#   ten minutes. The job that setup-panel.sh makes runs it over and over.
#
# Exits 3 on a machine without a panel, 4 when it posted nothing because the question may be an old one, and 1
# when the panel refuses. Needs jq.
#
# Environment variables it reads:
#   CHRISFLS_STACK_CONFIG_ROOT, XDG_CONFIG_HOME and XDG_DATA_HOME: as in setup-panel.sh.
#   CHRISFLS_STACK_PANEL: on a cloud machine, the secret that "setup-panel.sh cloud" made: a panel's name, address,
#     pattern and key, as JSON.
#   T3CODE_THREAD_ID, AMP_CURRENT_THREAD_ID, AGENT_THREAD_ID, CODEX_THREAD_ID, OPENCODE_SESSION_ID and
#     CLAUDE_CODE_SESSION_ID: the agent thread, the first one that is set.
set -euo pipefail

root="${XDG_DATA_HOME:-$HOME/.local/share}/chrisfls-stack/panel"
panels="${CHRISFLS_STACK_CONFIG_ROOT:-${XDG_CONFIG_HOME:-$HOME/.config}/chrisfls-stack}/panels"

usage() { sed -n '7,24s/^# \{0,1\}//p' "${BASH_SOURCE[0]}" >&2; exit 2; }
fail() { echo "panel: $*" >&2; exit 1; }

cloud=""
[[ -s "$panels" || -z "${CHRISFLS_STACK_PANEL:-}" ]] || cloud=1
[[ -n "$cloud" || (-s "$panels" && -x "$root/run") ]] || { echo "panel: this machine has no panel" >&2; exit 3; }
command -v jq >/dev/null || fail "jq is missing"

# The first message of an Amp thread ends with this line, which tells the user and "watch" where it came from.
from_amp='Asked from [this Amp thread](https://ampcode.com/threads/'

bring_replies() { # panel, port
  local at="http://localhost:$2/api/inbox/threads" data="$root/data/$1" open archived cursor thread moved seen last said amp failed=""
  open="$(curl -fs -m 10 "$at")" || return 0
  cursor="$(jq -r .cursor <<<"$open")"
  [[ "$(cat "$data/watched" 2>/dev/null)" != "$cursor" ]] || return 0
  archived="$(curl -fs -m 10 "$at/archived")" || return 0
  mkdir -p "$data/brought"
  while IFS=$'\t' read -r thread moved; do
    # What this thread's file holds: when the thread last moved, and the last reply brought from it.
    seen="" last=""
    [[ ! -e "$data/brought/$thread" ]] || IFS=$'\t' read -r seen last <"$data/brought/$thread" || true
    [[ "$seen" != "$moved" ]] || continue
    # A reply that Amp did not take goes again each minute, for a day. It stays in the panel anyway.
    [[ -z "$(find "$data/brought/$thread.tried" -mmin -2 2>/dev/null)" ]] || { failed=1; continue; }
    said="$(curl -fs -m 10 "$at/$thread" | jq -c --arg last "$last" --arg from "$from_amp" '
      .thread as $thread | ($thread.messages | map(.id) | index($last) // -1) as $at
      | [$thread.messages[$at + 1:][] | select(.author.kind == "person")] as $new
      | {amp: ([$thread.messages[0].body | split("\n")[] | select(startswith($from)) | .[($from | length):] | capture("^(?<id>T-[0-9a-f-]{36})\\)\\.$").id][0] // ""),
         last: ($new[-1].id // $last), new: ($new | length),
         text: ("The user replied in the panel, in \"\($thread.subject // "")\":" + ([$new[]
           | "\n\n" + .body + ([.attachments[]? | "\n\nThe user attached \(.name), which is only in the panel."] | join(""))] | join("")))}')" || { failed=1; continue; }
    amp="$(jq -r 'select(.new > 0) | .amp' <<<"$said")"
    if [[ -n "$amp" ]]; then
      # A thread open in a terminal, or in one that closed, takes the reply too, and goes on once it is open.
      touch "$data/brought/$thread.tried"
      # Without a login, Amp opens the browser each time it starts, so it finds a stand-in for "open" first.
      mkdir -p "$root/quiet"
      [[ -x "$root/quiet/open" ]] || { printf '#!/bin/sh\n' >"$root/quiet/open"; chmod 755 "$root/quiet/open"; }
      if ! (cd "$root"; PATH="$root/quiet:$PATH" perl -e 'alarm 60; exec @ARGV' amp threads continue "$amp" -ox "$(jq -r .text <<<"$said")") </dev/null >"$data/brought/$thread.error" 2>&1; then
        echo "$(date '+%F %T') $1: Amp thread $amp did not take a reply: $(head -c 300 "$data/brought/$thread.error")" >&2
        [[ -e "$data/brought/$thread.first" ]] || touch "$data/brought/$thread.first"
        [[ -n "$(find "$data/brought/$thread.first" -mmin +1440 2>/dev/null)" ]] || { failed=1; continue; }
      fi
    fi
    printf '%s\t%s\n' "$moved" "$(jq -r .last <<<"$said")" >"$data/brought/$thread"
    rm -f "$data/brought/$thread".{tried,error,first}
  done < <(jq -r '(.sections[]?.threads[]?, .threads[]?) | [.thread_id, .last_at] | @tsv' <<<"$open$archived" | sort -u)
  [[ -n "$failed" ]] || printf '%s' "$cursor" >"$data/watched"
}

if [[ "${1:-}" == watch ]]; then
  while ((SECONDS < 600)); do
    # One panel that fails must not stop the others.
    while IFS=$'\t' read -r name port _; do bring_replies "$name" "$port" </dev/null || true; done <"$panels"
    sleep 4
  done
  exit 0
fi

remotes="$(git remote -v 2>/dev/null || true)"
panel="" url=""
if [[ -n "$cloud" ]]; then
  given() { jq -r ".$1" <<<"$CHRISFLS_STACK_PANEL" 2>/dev/null || fail "CHRISFLS_STACK_PANEL is not what setup-panel.sh cloud made"; }
  pattern="$(given pattern)"
  if [[ -z "$pattern" ]] || grep -qE -- "$pattern" <<<"$remotes"; then panel="$(given name)" url="$(given url)"; fi
else
  while IFS=$'\t' read -r name at address pattern; do
    if [[ -z "$pattern" ]] || grep -qE -- "$pattern" <<<"$remotes"; then panel="$name" url="http://${address/#-/localhost}:$at/"; break; fi
  done <"$panels"
fi
[[ -n "$panel" ]] || { echo "panel: no panel takes this project" >&2; exit 3; }

command="${1:-}"
[[ $# -eq 0 ]] || shift
if [[ "$command" == where ]]; then echo "$panel: $url"; exit 0; fi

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
  local session=() out program
  if [[ -n "$cloud" ]]; then
    program="$("$(dirname "${BASH_SOURCE[0]}")/setup-panel.sh" program)" || exit 1
    mkdir -p "$root/home"
    out="$(HOME="$root/home" PLANNOTATOR_DATA_DIR="$root/home" PLANNOTATOR_PAIRING="$(given pairing)" NO_ANON_PING=1 PLANNOTATOR_UPDATE_CHECK=0 \
      PLANNOTATOR_AUTO_UPDATE=0 PLANNOTATOR_INBOX_CONNECT=0 "$program" inbox call "$1" - <<<"$2" 2>"$folder/error")" ||
      fail "the panel refused: $(head -c 600 "$folder/error")"
    printf '%s' "$out"
    return
  fi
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
  local arguments sent body="$1" project="" files="$2" first=""
  if [[ "$(jq -r '.parts | length' "$state")" == 0 ]]; then begin "Work"; fi
  write_summary
  [[ -n "$(jq -r '.thread // ""' "$state")" ]] || first=1
  [[ -z "$first" || ! "$thread" =~ ^T-[0-9a-f-]{36}$ ]] || body+=$'\n\n'"$from_amp$thread)."
  # The panel's own computer reads the summary again as it changes, and names the project. A cloud machine sends a copy
  # with each message.
  if [[ -n "$cloud" ]]; then
    project="$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"): "
    [[ "$(jq '.parts[-1] | .outcome != null or .log != []' "$state")" == false ]] || files="$(jq -c --arg summary "$summary" '. + [$summary]' <<<"$files")"
  elif [[ -n "$first" ]]; then
    files="$(jq -c --arg summary "$summary" '. + [$summary]' <<<"$files")"
  fi
  arguments="$(jq -c --arg body "$body" --argjson files "$files" --arg subject "$3" --arg project "$project" '
    if .thread then {$body, reply_to: .thread, attachments: $files}
    else {$body, subject: ($project + ((.parts[-1].request | select(. != "Work")) // $subject)), attachments: $files} end' "$state")"
  sent="$(call send_message "$arguments")" || exit 1 # set -e does not reach in here from "$(post ...)"
  [[ "$(jq -r '.queued // false' <<<"$sent")" != true ]] ||
    echo "panel: the computer with the panel is asleep or offline, or it ended this key. This waits at the relay, and shows in the panel once the computer is back. Never send it again." >&2
  change --argjson sent "$sent" '.thread //= $sent.thread_id | .url //= $sent.url'
  printf '%s' "$sent"
}
link() { jq -r --arg at "$url" '.url // $at' "$state"; }
questions() { # the thread's questions with their answers, one per line of JSON
  local full='{}'
  [[ -z "$(jq -r '.thread // ""' "$state")" ]] || full="$(call read_thread "$(jq -c '{thread_id: .thread, format: "full"}' "$state")")"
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
      elif .key == "" then "Sent while the computer with the panel was away, so its state is not known here. The answer comes in as a message. Never ask it again, here or in the chat."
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
    question="$(jq -c --arg text "$text" 'if .queued then {key: "", prompt: ($text | split("\n") | map(select(test("[^\\s]") and (startswith(":::") | not)))[0])}
      else .questions[0] // empty | {key, prompt} end' <<<"$sent")"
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
