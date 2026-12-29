#!/usr/bin/env bash
# Ask the user a question without stopping, sum up results and show files, in the panel beside the chat that
# setup-panel.sh installed here, or connected to on another computer. Agents of every harness run it from their
# shell. Each agent thread gets one thread in the panel, and the user's answer comes back into the agent thread as a
# message. A cloud machine, such as an Amp orb, reaches a panel on a server directly, with a key. It reaches one on the
# user's computer through the relay of the panel's maker, end-to-end encrypted.
#
# Usage: panel.sh ask <short-name> [--new] <question.md
#   Asks once. The question is on the first line, then why it matters, then one "- [ ] <choice> — <what it
#   changes>" line per choice, then "Recommended: <choice>", and "Holds up: <work that waits>" if any does.
#   A name this thread used already returns the open question or its answer, and posts nothing. With another
#   name, a thread that asked before first sees those questions, and posts only with --new.
# Usage: panel.sh open
#   Lists every question of this thread, with its answer or its state.
# Usage: panel.sh withdraw <short-name> ["<why>"]
#   Closes an open question of this thread, which nobody can answer there any more, and prints it, to ask it in the
#   chat. It leaves an answered one alone, and one where the user picked a choice and has not sent it, and says so.
# Usage: panel.sh request "<what the user just asked, in a few words>"
#   Starts a new part of the summary. Run it before the first result after a message that the user wrote.
# Usage: panel.sh did changed|found|failed|next "<one result>"
# Usage: panel.sh outcome "<one sentence>"
#   Puts the outcome on top of the summary, and tells the user that there is news.
# Usage: panel.sh show "<what to look at>" <picture, video, page or other file>...
# Usage: panel.sh where
#   Prints this project's panel and its address.
# Usage: panel.sh watch
#   Puts what the user replies in the panels of this computer into the Amp threads that asked, wherever they run, and
#   what they reply in panels on other computers into this computer's T3 Code and Amp threads, and into those of the
#   cloud machines it gave a key to, for ten minutes. The job that setup-panel.sh makes runs it over and over.
# Usage: panel.sh webhook <address>
#   In an Amp orb, notes the webhook that wakes this thread, so that the computer that made the key for cloud machines
#   needs no Amp login. The plugin's Amp code runs it, and "replies".
# Usage: panel.sh replies [read]
#   Prints what the user replied in this thread's panel on a server since the last "replies read", for the webhook.
#
# Exits 3 on a machine without a panel, or when "where" finds the panel's computer off, 4 when it posted nothing because
# the question may be an old one, and 1 when the panel refuses. Needs jq, and curl for a panel on another computer.
#
# Environment variables it reads:
#   CHRISFLS_STACK_CONFIG_ROOT, XDG_CONFIG_HOME and XDG_DATA_HOME: as in setup-panel.sh.
#   CHRISFLS_STACK_PANEL: on a cloud machine, the secret that "setup-panel.sh cloud" made: a panel's name, address,
#     pattern and key, as JSON.
#   T3CODE_THREAD_ID, AMP_CURRENT_THREAD_ID, AGENT_THREAD_ID, CODEX_THREAD_ID, OPENCODE_SESSION_ID and
#     CLAUDE_CODE_SESSION_ID: the agent thread, the first one that is set.
set -euo pipefail

root="${XDG_DATA_HOME:-$HOME/.local/share}/chrisfls-stack/panel"
config="${CHRISFLS_STACK_CONFIG_ROOT:-${XDG_CONFIG_HOME:-$HOME/.config}/chrisfls-stack}"
panels="$config/panels"
keys="$config"

usage() { sed -n '8,34s/^# \{0,1\}//p' "${BASH_SOURCE[0]}" >&2; exit 2; }
fail() { echo "panel: $*" >&2; exit 1; }

cloud=""
[[ -s "$panels" || -z "${CHRISFLS_STACK_PANEL:-}" ]] || cloud=1
[[ -n "$cloud" || -s "$panels" ]] || { echo "panel: this machine has no panel" >&2; exit 3; }
command -v jq >/dev/null || fail "jq is missing"

# The first message of an Amp thread ends with this line, which tells the user and "watch" where it came from.
from_amp='Asked from [this Amp thread](https://ampcode.com/threads/'
# An orb with a webhook puts the last part of its address behind the thread's id, as "#wake=<part>".
# For jq, with $from as from_amp: "wake=<part>", or else the id of that Amp thread, or null.
asked_from_amp='def asked_from_amp: [split("\n")[] | select(startswith($from)) | .[($from | length):]
  | capture("^(?<id>T-[0-9a-f-]{36})(#(?<wake>wake=[A-Za-z0-9_-]+))?\\)\\.$") | .wake // .id][0];'
webhooks=https://ampcode.com/api/plugin-triggers/webhooks/

send_to_amp() { # Amp thread, text, file for what goes wrong
  # Without a login, Amp opens the browser each time it starts, so it finds a stand-in for that first. A thread open
  # in a terminal, or in one that closed, takes the reply too, and goes on once it is open.
  mkdir -p "$root/quiet"
  [[ -x "$root/quiet/open" ]] || { printf '#!/bin/sh\n' >"$root/quiet/open"; cp "$root/quiet/open" "$root/quiet/xdg-open"; chmod 755 "$root/quiet/"*; }
  (cd "$root" && PATH="$root/quiet:$PATH" exec perl -e 'alarm 60; exec @ARGV' amp threads continue "$1" -ox "$2") </dev/null >"$3" 2>&1
}

wake_orb() { # wake=<last part of the webhook's address>, the reply's id, file for what goes wrong
  # The webhook only wakes the orb, which then reads the reply with its own key, so whoever learns the address can put
  # nothing into the thread.
  local code
  code="$(curl -sS -m 20 -o /dev/null -w '%{http_code}' -X POST -H "Idempotency-Key: $2" -K - <<<"url = \"$webhooks${1#wake=}\"" 2>"$3")" || return 1
  [[ "$code" != 404 ]] || echo "its thread is archived" >"$3"
  [[ "$code" == 2?? ]] || { [[ -s "$3" ]] || echo "Amp answered $code" >"$3"; return 1; }
}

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
    said="$(curl -fs -m 10 "$at/$thread" | jq -c --arg last "$last" --arg from "$from_amp" "$asked_from_amp"'
      .thread as $thread | ($thread.messages | map(.id) | index($last) // -1) as $at
      | [$thread.messages[$at + 1:][] | select(.author.kind == "person")] as $new
      | {amp: ($thread.messages[0].body | asked_from_amp // ""),
         last: ($new[-1].id // $last), new: ($new | length),
         text: ("The user replied in the panel, in \"\($thread.subject // "")\":" + ([$new[]
           | "\n\n" + .body + ([.attachments[]? | "\n\nThe user attached \(.name), which is only in the panel."] | join(""))] | join("")))}')" || { failed=1; continue; }
    amp="$(jq -r 'select(.new > 0) | .amp' <<<"$said")"
    if [[ -n "$amp" ]]; then
      touch "$data/brought/$thread.tried"
      if ! send_to_amp "$amp" "$(jq -r .text <<<"$said")" "$data/brought/$thread.error"; then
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

# A panel on another computer has no port in the list of panels. Its calls go through its door for agents elsewhere,
# with this computer's key.
door() { # panel, address, action, file with the arguments as JSON; on failure, prints why
  local answer
  answer="$(jq -cn --arg tool "$3" --slurpfile arguments "$4" '{$tool, arguments: $arguments[0]}' |
    curl -sS -m 120 -H "@$keys/panel-$1.key" -H 'Content-Type: application/json' --data-binary @- "$2/api/inbox/agent/call" 2>&1)" ||
    { printf '%s does not answer: %s' "$2" "$answer"; return 1; }
  jq -ce '.result | select(. != null and .isError != true) | .structuredContent' <<<"$answer" 2>/dev/null && return
  # The web server in front of a panel that is off answers with a page.
  jq -r '"the panel refused: " + (.error // .result.content[0].text | tostring)' <<<"$answer" 2>/dev/null ||
    printf '%s does not answer: %s' "$2" "$(sed 's/<[^>]*>//g' <<<"$answer" | tr -s '[:space:]' ' ' | head -c 150)"
  return 1
}

take_file() { # panel, address, message, the attachment's id, target file
  local offset=0 piece
  : >"$5.part"
  while [[ "$offset" != null ]]; do
    piece="$(door "$1" "$2" fetch_file <(jq -cn --arg message_id "$3" --arg file "$4" --argjson offset "$offset" '{$message_id, $file, $offset}'))" || return 1
    jq -r .data <<<"$piece" | base64 -d >>"$5.part"
    offset="$(jq -r .next_offset <<<"$piece")"
  done
  mv -f "$5.part" "$5"
}

read_replies() { # panel, address, the panel's thread, the last reply read; sets text and last_reply, both empty without a new one
  local replies message id name file
  text="" last_reply=""
  replies="$(door "$1" "$2" read_thread <(jq -cn --arg id "$3" '{thread_id: $id, format: "full"}') |
    jq -c --arg last "$4" '
      .thread as $thread | ($thread.messages | map(.id) | index($last) // -1) as $at
      | {subject: ($thread.subject // ""), new: [$thread.messages[$at + 1:][] | select(.author.kind == "person")]}')" || return 1
  last_reply="$(jq -r '.new[-1].id // ""' <<<"$replies")"
  [[ -n "$last_reply" ]] || return 0
  text="$(jq -r '"The user replied in the panel, in \"\(.subject)\":", (.new[] | "", .body)' <<<"$replies")"
  while IFS=$'\t' read -r message id name; do
    [[ -n "$id" ]] || continue
    file="$id-$name"
    file="$root/data/$1/files/${file//[^A-Za-z0-9._-]/-}"
    mkdir -p "$root/data/$1/files"
    if [[ -s "$file" ]] || take_file "$1" "$2" "$message" "$id" "$file"; then text+=$'\n\n'"The user attached: $file"
    else text+=$'\n\n'"The user attached $name, which is only in the panel: $2/#thread=$3"; fi
  done < <(jq -r '.new[] | .id as $message | .attachments[]? | [$message, .id, .name] | @tsv' <<<"$replies")
}

# Each thread that waits has a file, $root/data/<panel>/wake/<the panel's thread>, with the T3 Code or Amp thread's id,
# or with "wake=" and the last part of an orb's webhook.
# The computer that gave cloud machines a key makes the files of their threads here, with "-" for a thread of no cloud
# machine.
bring_server_replies() { # panel, address
  local list thread newest wake amp text last_reply everyone=""
  # Without "anyone", the panel lists only the threads that this computer's own key started.
  [[ ! -e "$root/data/$1/cloud" ]] || everyone=', "asked_by": "anyone"'
  list="$(door "$1" "$2" read_thread <(echo "{\"limit\": 50$everyone}"))" || return 0
  while IFS=$'\t' read -r thread newest; do
    wake="$root/data/$1/wake/$thread"
    if [[ ! -e "$wake" && -e "$root/data/$1/cloud" ]]; then
      amp="$(door "$1" "$2" read_thread <(jq -cn --arg id "$thread" '{thread_id: $id, format: "full"}') |
        jq -er --arg from "$from_amp" "$asked_from_amp"' .thread.messages[0].body | asked_from_amp // "-"')" || continue
      mkdir -p "${wake%/*}"
      printf '%s' "$amp" >"$wake"
    fi
    [[ -s "$wake" && "$(cat "$wake")" != - && "$(cat "$wake.brought" 2>/dev/null)" != "$newest" ]] || continue
    # A thread that could not take its reply gets it later.
    [[ -z "$(find "$wake.error" -mmin -2 2>/dev/null)" ]] || continue
    amp="$(cat "$wake")"
    [[ "$amp" == wake=* ]] || read_replies "$1" "$2" "$thread" "$(cat "$wake.brought" 2>/dev/null)" || continue
    if case "$amp" in
      wake=*) wake_orb "$amp" "$newest" "$wake.error" ;;
      T-*) send_to_amp "$amp" "$text" "$wake.error" ;;
      *) t3 thread send "$amp" - --json <<<"$text" >/dev/null 2>"$wake.error" ;;
    esac ||
      grep -qiE 'was not found|archived|does not exist' "$wake.error"; then
      # A thread that is gone never gets it. The reply stays in the panel.
      printf '%s' "$newest" >"$wake.brought"
      rm -f "$wake.error"
    fi
  done < <(jq -r '.threads[] | select(.last_person_message_id) | [.thread_id, .last_person_message_id] | @tsv' <<<"$list")
}

if [[ "${1:-}" == watch ]]; then
  while ((SECONDS < 600)); do
    # One panel that fails must not stop the others.
    while IFS=$'\t' read -r name at address _; do
      if [[ "$at" == - ]]; then bring_server_replies "$name" "$address"; else bring_replies "$name" "$at"; fi </dev/null || true
    done <"$panels"
    sleep 4
  done
  exit 0
fi

remotes="$(git remote -v 2>/dev/null || true)"
panel="" url=""
server=""
if [[ -n "$cloud" ]]; then
  given() { jq -r ".$1" <<<"$CHRISFLS_STACK_PANEL" 2>/dev/null || fail "CHRISFLS_STACK_PANEL is not what setup-panel.sh cloud made"; }
  pattern="$(given pattern)"
  if [[ -z "$pattern" ]] || grep -qE -- "$pattern" <<<"$remotes"; then panel="$(given name)" url="$(given url)"; fi
  if [[ -n "$panel" && "$(given key)" != null ]]; then
    # A panel on a server.
    server="${url%/}" keys="$root/home"
    mkdir -p "$keys"
    (umask 077; printf 'Authorization: Bearer %s\n' "$(given key)" >"$keys/panel-$panel.key")
  fi
else
  while IFS=$'\t' read -r name at address pattern; do
    if [[ -z "$pattern" ]] || grep -qE -- "$pattern" <<<"$remotes"; then panel="$name"; break; fi
  done <"$panels"
  if [[ "$at" == - ]]; then server="$address" url="$address/"; else url="http://${address/#-/localhost}:$at/"; fi
fi
[[ -n "$panel" ]] || { echo "panel: no panel takes this project" >&2; exit 3; }
[[ -n "$cloud$server" || -x "$root/run" ]] || { echo "panel: this machine has no panel" >&2; exit 3; }

command="${1:-}"
[[ $# -eq 0 ]] || shift
if [[ "$command" == where ]]; then
  # Each session starts with this call, so it gives up soon. A cloud machine reaches only the panel's door for agents,
  # from farther away.
  reached() {
    if [[ -z "$cloud" ]]; then curl -fs --connect-timeout 1 -m 3 -o /dev/null "$url"
    else curl -fs --connect-timeout 3 -m 5 -o /dev/null -H "@$keys/panel-$panel.key" -H 'Content-Type: application/json' \
      -d '{"tool": "whoami", "arguments": {}}' "$server/api/inbox/agent/call"; fi
  }
  [[ -z "$server" ]] || reached || { echo "panel: $server does not answer, so go on without a panel" >&2; exit 3; }
  echo "$panel: $url"
  exit 0
fi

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
  if [[ -n "$server" ]]; then
    printf '%s' "$2" >"$folder/arguments.json"
    out="$(door "$panel" "$server" "$1" "$folder/arguments.json")" || fail "$out"
    printf '%s' "$out"
    return
  fi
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
send_file() { # file: puts it on the panel's computer, in pieces, and prints what a message attaches it with
  local id pieces piece index=0
  [[ -s "$1" ]] || fail "$1 is empty"
  id="$(date +%s)-$$-$RANDOM$RANDOM"
  rm -rf "${folder:?}"/pieces.* # what a call that failed left
  pieces="$(mktemp -d "$folder/pieces.XXXXXX")"
  split -b 8388608 -a 4 "$1" "$pieces/"
  for piece in "$pieces"/*; do
    base64 <"$piece" | tr -d '\n' >"$folder/piece"
    jq -cn --arg id "$id" --argjson index "$index" --rawfile data "$folder/piece" '{upload_id: $id, $index, $data}' >"$folder/piece.json"
    door "$panel" "$server" upload_piece "$folder/piece.json" >"$folder/error" || fail "the panel did not take $1: $(cat "$folder/error")"
    rm -f "$piece"
    index=$((index + 1))
  done
  rm -f "$folder/piece" "$folder/piece.json"
  rmdir "$pieces"
  call upload_finish "$(jq -cn --arg id "$id" --arg name "$(basename "$1")" --argjson size "$(($(wc -c <"$1")))" \
    --arg sha256 "$(shasum -a 256 "$1" | cut -d' ' -f1)" '{upload_id: $id, $name, $size, $sha256}')" >/dev/null
  jq -cn --arg id "$id" '{upload: $id}'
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
project_name() { # its repository's, because cloud machines and worktrees give the folder names of their own
  local name
  name="$(git remote get-url origin 2>/dev/null || true)"
  name="${name%/}"
  name="${name%.git}"
  name="${name##*[:/]}"
  echo "${name:-$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)")}"
}
post() { # body, attachments as JSON, subject
  local arguments sent body="$1" project="" files="$2" first=""
  if [[ "$(jq -r '.parts | length' "$state")" == 0 ]]; then begin "Work"; fi
  write_summary
  [[ -n "$(jq -r '.thread // ""' "$state")" ]] || first=1
  # For a panel on another computer, the job of this computer knows the thread, below. A cloud machine has no such job.
  [[ -z "$first" || ( -n "$server" && -z "$cloud" ) || ! "$thread" =~ ^T-[0-9a-f-]{36}$ ]] || body+=$'\n\n'"$from_amp$thread$(cat "$folder/webhook" 2>/dev/null))."
  # The panel's own computer reads the summary again as it changes, and names the project. Another computer or a cloud
  # machine sends a copy with each message, and the panel files the threads of a computer together.
  if [[ -n "$server" ]]; then
    project="$(project_name): "
    files="$(jq -r '.[]' <<<"$2" | { cat; jq -r --arg summary "$summary" '.parts[-1] | select(.outcome or .log != []) | $summary' "$state"; } |
      while IFS= read -r file; do send_file "$file" || exit 1; done | jq -cs .)" || exit 1
  elif [[ -n "$cloud" ]]; then
    project="$(project_name): "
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
  if [[ -n "$server" && -z "$cloud" ]] && [[ -n "${T3CODE_THREAD_ID:-}" || "$thread" =~ ^T-[0-9a-f-]{36}$ ]]; then
    mkdir -p "$root/data/$panel/wake"
    printf '%s' "$thread" >"$root/data/$panel/wake/$(jq -r .thread "$state")"
  fi
  printf '%s' "$sent"
}
link() { jq -r --arg at "$url" '.url // $at' "$state"; }
questions() { # the thread's questions with their answers, one per line of JSON
  local full='{}'
  [[ -z "$(jq -r '.thread // ""' "$state")" ]] || full="$(call read_thread "$(jq -c '{thread_id: .thread, format: "full"}' "$state")")" || return 1
  jq -c --argjson full "$full" '
    ([$full.thread.messages[]?.questions[]? | {key, value: .}] | from_entries) as $live
    | .asked | to_entries[] | .value + {name: .key, now: $live[.value.key]}' "$state"
}
tell() { # questions on stdin, as the agent reads them
  jq -r '
    def words: [(.selected // [])[], (.other // empty), (.text // empty)] | join("; ")
      | if . == "" then "skipped, so decide it yourself" else . end;
    "- \(.name): \(.prompt)\n    " + (
      if .now.state == "picked" then "Open. The user picked \(.now.answer | words) in the panel and has not sent it, so it may still change. Never ask it again: tell the user to send it there."
      elif .now.answer then "Answered: \(.now.answer | words)" + (.now.answer.note // "" | if . == "" then "" else ". Note: \(.)" end)
      elif .key == "" then "Sent while the computer with the panel was away, so its state is not known here. The answer comes in as a message. Never ask it again, here or in the chat."
      elif .withdrawn then "Withdrawn from the panel: \(.withdrawn)"
      elif .now.state == "closed" or .now.state == "superseded" then "Closed without an answer."
      else "Open, with no answer yet. If nothing else can go on now, the user should not have to open the panel for it: before you end the turn, run \"panel.sh withdraw \(.name)\", then ask it with your built-in tool for asking the user. Leave it in the panel, and ask it nowhere else, only while other work goes on, or if you have no such tool." end)'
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
  withdraw)
    name="${1:-}" why="${2:-Asked in the chat instead.}"
    [[ -n "$name" ]] || usage
    known="$(questions)"
    same="$(jq -c --arg name "$name" 'select(.name == $name)' <<<"$known")"
    [[ -n "$same" ]] || fail "this thread asked no question named $name. See: panel.sh open"
    if [[ "$(jq '.now.state == "open"' <<<"$same")" != true ]]; then
      echo "Nothing was withdrawn:"
      tell <<<"$same"
      exit 0
    fi
    sent="$(call send_message "$(jq -c --arg why "$why" '{reply_to: .now.message_id, body: $why, supersedes: ["\(.now.message_id)/\(.key)"], reason: $why}' <<<"$same")")"
    [[ "$(jq -r '.queued // false' <<<"$sent")" != true ]] ||
      fail "the computer with the panel is asleep or offline, so the question may still get an answer there. Never ask it again"
    change --arg name "$name" --arg why "$why" '.asked[$name].withdrawn = $why'
    echo "Withdrawn from the panel. Ask it now with your built-in tool for asking the user. If the user closes that without an answer, hold the question, and never put it back in the panel. The question was:"
    jq -r '.prompt, (.now.context // empty | select(. != "")), (.now.choices[]? | "- \(.label)" + (if (.description // "") == "" then "" else " — \(.description)" end) + (if .recommended then " (Recommended)" else "" end))' <<<"$same"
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
  webhook)
    [[ -n "$server" ]] || fail "only a panel on a server uses the webhook"
    [[ "${1:-}" == "$webhooks"* && "${1#"$webhooks"}" =~ ^[A-Za-z0-9_-]+$ ]] || fail "this address is no webhook of Amp"
    (umask 077; printf '#wake=%s' "${1#"$webhooks"}" >"$folder/webhook")
    ;;
  replies)
    [[ -n "$server" ]] || usage
    if [[ "${1:-}" == read ]]; then change '.read = .handed'; exit 0; fi
    at="$(jq -r '.thread // ""' "$state")"
    [[ -n "$at" ]] || exit 0
    read_replies "$panel" "$server" "$at" "$(jq -r '.read // ""' "$state")" || fail "$server does not answer"
    [[ -n "$last_reply" ]] || exit 0
    change --arg id "$last_reply" '.handed = $id'
    printf '%s\n' "$text"
    ;;
  *) usage ;;
esac
