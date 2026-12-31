#!/usr/bin/env bash
# Write the user's choice of how agents work into the instructions that their agent apps load in every
# conversation, such as ~/.claude/CLAUDE.md. The skill setup-stack asks the questions and runs this. No model
# writes the text: it comes from skills/setup-stack/references/instructions.md, and from the "## Essentials"
# section of each skill that a line there opens with, so the same answers always give the same text, in the order
# of that file.
#
# Usage: setup-instructions.sh questions
#   Prints the question of each part, with what a yes and a no give.
# Usage: setup-instructions.sh status
#   Prints a line for each agent app found on this computer: its name, its file, and the parts on there. It says
#   "old text" when the file holds other text than this version writes for those parts.
# Usage: setup-instructions.sh check FOLDER
#   For a repository that holds the text in its own files, such as a plugin's session-context.md. Prints a line for
#   each Markdown file at its root whose text is not what this version writes, and exits 1 when there is any.
# Usage: setup-instructions.sh show recommended | <part>=yes|no...
#   Prints the text for these answers, and changes nothing.
# Usage: setup-instructions.sh write <app|path>[,<app|path>...] recommended | <part>=yes|no...
#   Puts that text into the file of each app, or into the file at a path with a slash, such as ./AGENTS.md. It
#   replaces the text of an earlier run, and leaves the rest of the file as it is. With every answer no, it removes
#   the text.
# Usage: setup-instructions.sh remove <app|path>[,<app|path>...]
#
# recommended is a yes to every part. Explicit choices need an answer for each part. Older commands
# that answer the original parts can omit audit, which then defaults to no.
#
# The apps are claude, codex, amp, opencode and antigravity. OpenCode reads Claude Code's file until it has one of
# its own, so it gets one only when Claude Code has none.
#
# Environment variables it reads:
#   HOME: where the apps' folders are.
#   CLAUDE_CONFIG_DIR and CODEX_HOME: where Claude Code's and Codex's folders are, when moved.
#   XDG_CONFIG_HOME: where OpenCode's folder is, when moved.
set -euo pipefail

skills="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/skills"
source_file="$skills/setup-stack/references/instructions.md"
begin='<!-- Begin chrisfls-stack setup'
end='<!-- End chrisfls-stack setup -->'

die() { echo "setup-instructions: $1" >&2; exit "${2:-1}"; }
usage() { sed -n 's/^# Usage: /usage: /p' "${BASH_SOURCE[0]}" >&2; exit 2; }

parts=()
while read -r part; do parts+=("$part"); done < <(sed -n 's/^## \([a-z][a-z-]*\)$/\1/p' "$source_file")

section() { awk -v h="## $1" '/^## / { on = $0 == h; next } on' "$source_file"; }

# essentials: copies stdin, and adds the bullets of a skill's "## Essentials" section under each line that opens
# with "- [[skill:<name>]]".
essentials() {
  local line name
  while IFS= read -r line; do
    printf '%s\n' "$line"
    [[ "$line" == "- [[skill:"* ]] || continue
    name="${line#*skill:}" name="${name%%]]*}"
    [[ -f "$skills/$name/SKILL.md" ]] || die "$source_file names no skill: $name"
    awk '/^## / { on = $0 == "## Essentials"; next } on && NF { print "  " $0 }' "$skills/$name/SKILL.md"
  done
}

# text PART...: the whole block for the parts that are on, which come in the order of the source file.
text() {
  local part
  printf '%s: %s. Written by /chrisfls-stack:setup-stack, which replaces this block. -->\n' "$begin" "$*"
  section Opening | sed '/./,$!d'
  for part; do section "$part" | sed -n 's/^> //p' | essentials; done
  printf '%s\n' "$end"
}

# answers ARG...: sets on to the parts with a yes.
on=()
audit_omitted=false
answers() {
  local arg part found given=" "
  on=()
  if [[ $# == 1 && "$1" == recommended ]]; then on=("${parts[@]}"); return; fi
  for arg; do
    [[ "$arg" =~ ^([a-z-]+)=(yes|no)$ ]] || die "\"$arg\" is not recommended or <part>=yes|no" 2
    [[ " ${parts[*]} " == *" ${BASH_REMATCH[1]} "* ]] || die "no part named ${BASH_REMATCH[1]}; the parts are ${parts[*]}" 2
    [[ "$given" != *" ${BASH_REMATCH[1]}="* ]] || die "${BASH_REMATCH[1]} has two answers" 2
    given+="$arg "
  done
  for part in "${parts[@]}"; do
    case "$given" in
      *" $part=yes "*) on+=("$part") ;;
      *" $part=no "*) ;;
      *)
        [[ "$part" == audit ]] || die "$part has no answer; add $part=yes or $part=no" 2
        audit_omitted=true
        ;;
    esac
  done
}

claude_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
opencode_dir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"

app_dir() {
  case "$1" in
    claude) echo "$claude_dir" ;;
    codex) echo "${CODEX_HOME:-$HOME/.codex}" ;;
    amp) echo "$HOME/.config/amp" ;;
    opencode) echo "$opencode_dir" ;;
    antigravity) echo "$HOME/.gemini" ;;
    *) return 1 ;;
  esac
}

file_of() { # app or path
  local dir
  if [[ "$1" == */* ]]; then
    [[ ! -d "$1" ]] || die "$1 is a folder" 2
    [[ -d "$(dirname "$1")" ]] || die "no folder $(dirname "$1")" 2
    echo "$1"
    return
  fi
  dir="$(app_dir "$1")" || die "no app named $1; it takes claude, codex, amp, opencode and antigravity, or a path with a slash" 2
  [[ -d "$dir" ]] || die "$1 is not on this computer: no folder $dir" 2
  case "$1" in
    claude) echo "$dir/CLAUDE.md" ;;
    antigravity) echo "$dir/GEMINI.md" ;;
    opencode) if [[ ! -e "$dir/AGENTS.md" && -e "$claude_dir/CLAUDE.md" ]]; then echo "$claude_dir/CLAUDE.md"; else echo "$dir/AGENTS.md"; fi ;;
    *) echo "$dir/AGENTS.md" ;;
  esac
}

# block FILE: the block the file holds, if any. Fails when its markers do not pair up.
block() {
  [[ -f "$1" ]] || return 0
  awk -v b="$begin" -v e="$end" '
    index($0, b) == 1 { if (on || seen++) exit bad = 1; on = 1 }
    on { print }
    $0 == e { if (!on) exit bad = 1; on = 0 }
    END { exit bad || on }' "$1" || die "$1 holds a broken block of this script; repair its Begin and End lines first"
}

# parts_of BLOCK: the parts that its first line names.
parts_of() { head -n 1 <<<"$1" | sed 's/^[^:]*: \([a-z -]*\)\..*/\1/'; }

# answers_for "PART...": the answers that turn these parts on, as this script takes them.
answers_for() {
  local part all=""
  for part in "${parts[@]}"; do
    if [[ " $1 " == *" $part "* ]]; then all+=" $part=yes"; else all+=" $part=no"; fi
  done
  echo "${all# }"
}

# put FILE [PART...]: replaces the block in place, or adds it at the end of the file, or removes it with no part.
put() {
  local file="$1" old new
  shift
  old="$(block "$file")"
  if $audit_omitted && [[ " $(parts_of "$old") " == *" audit "* ]]; then
    printf '%s: omitted audit defaults to no. Pass audit=yes to keep it.\n' "$file" >&2
  fi
  new="$(mktemp "${TMPDIR:-/tmp}/setup-instructions.XXXXXX")"
  if (($#)); then text "$@" >"$new.block"; else : >"$new.block"; fi
  if [[ -n "$old" ]]; then
    awk -v b="$begin" -v e="$end" -v t="$new.block" '
      index($0, b) == 1 { while ((getline line < t) > 0) print line; skip = 1 }
      !skip { print }
      $0 == e { skip = 0 }' "$file" >"$new"
  else
    # A last line without its newline gets one, and a blank line sets the block apart.
    if [[ -s "$file" ]]; then awk 1 "$file"; [[ ! -s "$new.block" ]] || echo; fi >"$new"
    cat "$new.block" >>"$new"
  fi
  if [[ -f "$file" ]] && cmp -s "$new" "$file"; then
    echo "$file: nothing to change"
  elif ! (($#)) && [[ -z "$old" ]]; then
    echo "$file: nothing to remove"
  elif ! grep -q '[^[:space:]]' "$new"; then
    # An empty file is no use, and would keep OpenCode from reading Claude Code's.
    rm -f "$file"
    echo "$file: removed, because nothing else was in it"
  else
    # Not mv, which would put a file in place of a link into the user's dotfiles.
    cat "$new" >"$file"
    if (($#)); then echo "$file: $*"; else echo "$file: removed the block"; fi
  fi
  rm -f "$new" "$new.block"
}

put_all() { # app|path,... [PART...]
  local target file targets files=()
  IFS=, read -ra targets <<<"$1"
  shift
  # Find every file, and check it, before the first change.
  for target in "${targets[@]}"; do
    file="$(file_of "$target")" || exit $?
    block "$file" >/dev/null
    [[ $'\n'"$(printf '%s\n' ${files[@]+"${files[@]}"})"$'\n' == *$'\n'"$file"$'\n'* ]] || files+=("$file")
  done
  for file in "${files[@]}"; do put "$file" "$@"; done
}

command="${1:-}"
[[ -z "$command" ]] || shift
case "$command" in
  questions)
    [[ $# == 0 ]] || usage
    for part in "${parts[@]}"; do
      printf '%s\n' "$part"
      section "$part" | sed -n -e 's/^- \(Question: \)/  \1/p' -e 's/^- \(Yes: \)/  \1/p' -e 's/^- \(No: \)/  \1/p'
    done
    ;;
  status)
    [[ $# == 0 ]] || usage
    found=
    for app in claude codex amp opencode antigravity; do
      [[ -d "$(app_dir "$app")" ]] || continue
      found=1
      file="$(file_of "$app")"
      old="$(block "$file")"
      if [[ -z "$old" ]]; then echo "$app: $file: none on"; continue; fi
      now="$(parts_of "$old")"
      note=
      # shellcheck disable=SC2086 # one word per part
      [[ "$old" == "$(text $now)" ]] || note=" (old text)"
      echo "$app: $file: $now$note"
    done
    [[ -n "$found" ]] || echo "No agent app found."
    ;;
  check)
    [[ $# == 1 ]] || usage
    bad=0
    for file in "$1"/*.md; do
      old="$(block "$file")"
      [[ -n "$old" ]] || continue
      now="$(parts_of "$old")"
      # shellcheck disable=SC2086 # one word per part
      [[ "$old" != "$(text $now)" ]] || continue
      bad=1
      echo "${file##*/}: its block of setup-instructions.sh has an older text; run ${BASH_SOURCE[0]} write $file $(answers_for "$now")"
    done
    exit "$bad"
    ;;
  show)
    (($#)) || usage
    answers "$@"
    if ((${#on[@]})); then text "${on[@]}"; else echo "Every answer is no, so there is no text."; fi
    ;;
  write)
    (($# > 1)) || usage
    targets="$1"
    shift
    answers "$@"
    put_all "$targets" ${on[@]+"${on[@]}"}
    ;;
  remove)
    [[ $# == 1 ]] || usage
    put_all "$1"
    ;;
  *) usage ;;
esac
