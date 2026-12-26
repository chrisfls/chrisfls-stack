#!/usr/bin/env bash
# Find the case behind a request: print short snippets of comments, and of what the user typed in past agent
# sessions, on the current repository. First the newest ones, whatever they say, then the ones that hold any of
# the given words, those with the most of the words first.
#
# Usage: find-case.sh [--days N] [--all] WORD...     (default: the last 14 days)
#   Run it in the repository that the request is about, never after a cd into this plugin's folder. Give two to
#   eight words that the case may use, such as: upload slow timeout. Case does not matter, and a word also
#   matches inside a longer one.
#
#   Comments: what people, not bots, wrote on pull requests, issues and code lines of the repository's GitHub
#     project, in its 1,000 newest comments of each kind, through gh. It says so when gh cannot read them.
#   Sessions: each message the user typed, with the start of the agent's answer, from the transcripts that
#     Claude Code and Codex keep on this machine, whatever app started them, archived ones too. A session counts
#     when the folder it ran in, or one above, has the repository's name, so that worktrees count and other
#     projects stay out. With --all, every project counts, for a request about no one repository. The current
#     session, subagents and messages from other agents are left out.
#
# Only reads. Needs jq. Environment variables it reads: HOME, CLAUDE_CONFIG_DIR, CODEX_HOME, TMPDIR, and
# CLAUDE_CODE_SESSION_ID and CODEX_THREAD_ID, the session to leave out.
set -uo pipefail

days=14 all=false
while (($#)); do
  case "$1" in
    --days) [[ "${2:-}" =~ ^[0-9]+$ ]] || { echo "find-case: --days takes a number" >&2; exit 2; }; days="$2"; shift 2 ;;
    --all) all=true; shift ;;
    *) break ;;
  esac
done
(($#)) || { echo "usage: find-case.sh [--days N] [--all] WORD..." >&2; exit 2; }
command -v jq >/dev/null || { echo "find-case: needs jq" >&2; exit 2; }

# An installed plugin is in no Git repository, unlike a checkout of it, which a request can be about.
plugin="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
if [[ "$(pwd -P)/" == "$plugin"/* ]] && ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "find-case: searched nothing, because this is the plugin's folder. Stay in the repository that the request is about, and run: $plugin/scripts/find-case.sh $*" >&2
  exit 2
fi

tmp="$(mktemp -d "${TMPDIR:-/tmp}/find-case.XXXXXX")" || exit 2
trap 'rm -rf "$tmp"' EXIT

words="$(jq -nc '$ARGS.positional | join(" ") | ascii_downcase | [splits("[^\\p{L}\\p{N}_.-]+") | select(length > 1)] | unique' --args -- "$@")"
# Items of {date, text, line}: the 8 newest, then the 12 with the most of the words. around(n) is n characters
# from shortly before the first word in the text.
defs='def low: ascii_downcase;
  def around($n): (low as $t | [$words[] as $w | $t | index($w) // empty] | min // 0) as $at | .[([$at - 100, 0] | max):][:$n] | gsub("\\s+"; " ");
  def pick: map(.n = (.text | low as $t | [$words[] | select(. as $w | $t | contains($w))] | length)) | sort_by(.date) | reverse
    | .[:8] as $new | (.[8:] | map(select(.n > 0)) | sort_by(-.n) | .[:12]) as $hit
    | if . == [] then "nothing" else "Newest:", ($new[] | .line), "With your words:", (if $hit == [] then "nothing more" else $hit[] | .line end) end;'

# First, since agents often cut long output with head.
echo "Open your plan or reply with the case below that fits, quoted with its date or link, and solve it first. If none fits, search the user's notes, tickets, messages, logs and, as the harnesses skill says, sessions of other harnesses, before you ask the user."
echo
echo "## Comments"
for p in 1 2 3 4 5 6 7 8 9 10; do
  for k in issues pulls; do
    gh api "repos/{owner}/{repo}/$k/comments?sort=created&direction=desc&per_page=100&page=$p" >"$tmp/$k-$p.json" 2>/dev/null &
  done
done
wait
if [[ -s "$tmp/issues-1.json" ]] && jq -e 'type == "array"' "$tmp/issues-1.json" >/dev/null 2>&1; then
  jq -rs --argjson words "$words" "$defs"' map(select(type == "array")) | add // [] | unique_by([.html_url, .body])
    | map(select(.user.type != "Bot" and (.body | startswith("<!--") | not))
      | {date: .created_at, text: .body, line: "- \(.created_at[:16]) \(.user.login) \(.html_url): \(.body | around(300))"})
    | pick' "$tmp"/*-*.json
else
  echo "gh could not read the comments of $PWD; run this in the repository that the request is about"
fi

# The repository's name: the folder of its main worktree, or of the repository that holds it as a submodule.
top="$PWD"
while up="$(git -C "$top" rev-parse --show-superproject-working-tree 2>/dev/null)" && [[ -n "$up" ]]; do top="$up"; done
if common="$(git -C "$top" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"; then
  top="${common%%/.git/modules/*}" top="${top%/.git}" # a worktree of a submodule shares the folder in modules/
fi
name="$(basename "$top")"
[[ "$all" == false ]] || name=""
echo "## What the user typed in sessions of the last $days days on ${name:-any project}, and the start of the answer"

# typed_in FILE: each message the user typed in the session FILE, as a {date, text, line} per line.
typed_in() {
  local f="$1"
  # The first line and the last 5 MB, from a whole line on, because one session can grow past 100 MB.
  if (($(wc -c <"$f") > 5000000)); then head -n 1 "$f"; tail -c 5000000 "$f" | tail -n +2; else cat "$f"; fi |
    jq -nc --arg f "$f" --arg name "$name" --argjson words "$words" "$defs"'
    def said: if type == "string" then . else map(.text // empty) | join(" ") end | gsub("\\s+"; " ");
    # Leaves out what the app, the harness or another agent put in the user'"'"'s place, and a command with nothing
    # after it, such as /compact, which the transcript names twice.
    def typed: gsub("</?command-(message|name|args)>"; " ")
      | select(test("^\\s*/?(\\S+)\\s+/?\\1\\s*$") | not)
      | select(test("^\\s*(<|# AGENTS.md|\\[T3 Code: the agent|\\[SYSTEM|\\[Request interr|This session is being continued|Base directory for this skill|Caveat:|Delegated task |Tool loaded)") | not);
    def here: $name == "" or (split("/") | index($name) != null);
    # A line of either tool, as {cwd, role, date, t}. Codex gives the folder only in some lines.
    def messages: foreach (inputs | objects) as $l ({cwd: ""};
      {cwd: ($l.cwd // ($l.payload | objects | .cwd) // .cwd), date: $l.timestamp}
      + if ($l.type == "user" or $l.type == "assistant") and $l.isMeta != true and $l.isSidechain != true then {role: $l.type, t: ($l.message.content // "" | said)}
        elif $l.type == "response_item" and $l.payload.type == "message" then {role: $l.payload.role, t: ($l.payload.content // "" | said)}
        else {t: ""} end;
      select(.t != "" and (.cwd | here)));
    # The last 40 messages of the session, the newest first, each with the first answer to it.
    reduce messages as $m ([];
      if $m.role == "user" then ([$m.t | typed][0] // "") as $u | if $u == "" then . else [{date: $m.date, u: $u, a: ""}] + .[:39] end
      elif $m.role == "assistant" and length > 0 and .[0].a == "" then .[0].a = $m.t else . end)
    | .[] | {date, text: "\(.u[:1500]) \(.a[:500])", line: "- \(.date[:16]) \($f)\n  user: \(.u | around(220))\n  answer: \(.a[:220])"}' 2>/dev/null
}

# The 60 newest sessions, so that a long history costs seconds, among those whose first folder is the
# repository's. An agent can leave hundreds of scripted runs a day in temporary folders, so --all skips those.
# Claude Code names the folder of a project's sessions by its path, with a dash for every other character.
{
  key="${name//[^a-zA-Z0-9]/-}"
  for d in "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects" "$HOME/.claude/projects"; do
    [[ ! -d "$d" ]] || find "$d" -name '*.jsonl' -mtime "-$days" -path "*-$key*/*" -not -path '*/subagents/*' -print0 2>/dev/null
  done
  d="${CODEX_HOME:-$HOME/.codex}/sessions"
  [[ ! -d "$d" ]] || find "$d" -name '*.jsonl' -mtime "-$days" -print0 2>/dev/null
} | xargs -0 awk -v n="/$name" '
    match($0, /"cwd": *"/) {
      cwd = substr($0, RSTART + RLENGTH); cwd = substr(cwd, 1, index(cwd, "\"") - 1) "/"
      if (n == "/" ? cwd !~ /^(\/private)?\/(tmp|var)\// : index(cwd, n "/")) printf "%s%c", FILENAME, 0
      nextfile
    }' 2>/dev/null | xargs -0 -r -s 1000000 ls -t 2>/dev/null | awk '!seen[$0]++' |
  grep -vF -e "${CLAUDE_CODE_SESSION_ID:-no session}.jsonl" -e "${CODEX_THREAD_ID:-no session}.jsonl" | head -n 60 |
  {
    i=0
    while IFS= read -r f; do
      i=$((i + 1))
      typed_in "$f" >"$tmp/session-$i" &
      ((i % 8)) || wait
    done
    wait
  }
find "$tmp" -name 'session-*' -exec cat {} + | jq -rs --argjson words "$words" "$defs pick"
[[ -z "$name" ]] || echo "(--all searches the sessions of every project)" 2>/dev/null
