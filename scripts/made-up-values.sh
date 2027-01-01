#!/usr/bin/env bash
# Fill in the made-up values of a skill test, so that a reader of the test sees at once that they are made up,
# while the agent under test gets values that look real.
#
# A test holds a tag in place of each value: {{made-up SHAPE: LABEL}}. LABEL says what the value stands for,
# such as "investor". The same tag always gives the same value, which comes only from its label and shape.
# SHAPE is one of:
#   first-name, last-name or person   a name; person is the first and the last name of the same label
#   a pattern                         9 becomes a digit, A an upper-case letter, a a lower-case letter and x a
#                                     hexadecimal digit, and every other character but a colon stays
# Patterns with the same label share their characters, kind by kind of placeholder: 999 gives the first three
# digits of £999,999.99, so a grader can look for a part of a value.
#
# Usage:
#   made-up-values.sh fill FILE...         replace each tag in the files, in place
#   made-up-values.sh show TEXT            print the text with its tags replaced
#   made-up-values.sh find VALUE FILE...   print each tag of the files that gives the value, to tell a made-up
#                                          value in a result from a real one; exit 1 when none does
#
# Exits 2 when a tag is malformed or the call is wrong. Needs git. Reads no environment variables.
set -euo pipefail

die() { echo "made-up-values: $*" >&2; exit 2; }
usage() { die "usage: made-up-values.sh fill FILE... | show TEXT | find VALUE FILE... (see the top of this script)"; }

first=(Agnes Bernard Cecily Douglas Edith Franklin Greta Howard Imogen Jasper Lavinia Mortimer Nora Osbert Prudence Quentin)
last=(Ashcombe Birtwell Coldbrook Dunmarsh Eastgrove Fernhurst Goldthorn Hartwick Inglemoor Larkfield Millbourne Northwold Oakenshaw Pellbridge Ravenhill Thistlewood)

bytes() { # label count -> that many numbers from 0 to 255, always the same ones for a label
  local hex="" i=0
  while ((${#hex} < $2 * 2)); do
    hex+="$(printf '%s#%s' "$1" "$i" | git hash-object --stdin)"
    i=$((i + 1))
  done
  for ((i = 0; i < $2; i++)); do printf '%d ' "0x${hex:i*2:2}"; done
}

value() { # shape label
  local shape="$1" b c out="" i n
  local upper=ABCDEFGHIJKLMNOPQRSTUVWXYZ lower=abcdefghijklmnopqrstuvwxyz hexa=0123456789abcdef
  read -ra b <<<"$(bytes "$2" $((${#shape} + 2)))"
  case "$shape" in
    first-name) printf '%s' "${first[b[0] % 16]}"; return ;;
    last-name) printf '%s' "${last[b[1] % 16]}"; return ;;
    person) printf '%s %s' "${first[b[0] % 16]}" "${last[b[1] % 16]}"; return ;;
  esac
  [[ "$shape" == *[9Aax]* ]] || die "\"$shape\" is no shape"
  n=0
  for ((i = 0; i < ${#shape}; i++)); do
    c="${shape:i:1}"
    case "$c" in
      # The first digit is never 0, so that an amount or a number keeps its length.
      9) if ((n == 0)); then out+=$((b[n] % 9 + 1)); else out+=$((b[n] % 10)); fi ;;
      A) out+="${upper:b[n] % 26:1}" ;;
      a) out+="${lower:b[n] % 26:1}" ;;
      x) out+="${hexa:b[n] % 16:1}" ;;
      *) out+="$c"; continue ;;
    esac
    n=$((n + 1))
  done
  printf '%s' "$out"
}

tag_re='\{\{made-up ([^:{}]+): ([^{}]+)\}\}'
fill_text() { # text -> the text with its tags replaced, in $filled
  local rest="$1" v
  filled=""
  while [[ "$rest" =~ $tag_re ]]; do
    v="$(value "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}")" || exit 2
    filled+="${rest%%"${BASH_REMATCH[0]}"*}$v"
    rest="${rest#*"${BASH_REMATCH[0]}"}"
  done
  filled+="$rest"
  [[ "$filled" != *'{{made-up'* ]] || die "a tag is not {{made-up SHAPE: LABEL}}: {{made-up${filled#*'{{made-up'}"
}

(($# >= 2)) || usage
cmd="$1"; shift
case "$cmd" in
  show) fill_text "$*"; printf '%s\n' "$filled" ;;
  fill)
    for f in "$@"; do
      grep -qF '{{made-up' "$f" || continue
      text="$(cat "$f"; printf x)" # the x keeps the empty lines at the end
      fill_text "${text%x}"
      printf '%s' "$filled" >"$f"
    done ;;
  find)
    wanted="$1" found=1; shift
    (($#)) || usage
    while IFS= read -r tag; do
      [[ -n "$tag" ]] || continue
      fill_text "$tag"
      [[ "$filled" != "$wanted" ]] || { printf '%s\n' "$tag"; found=0; }
    done <<<"$(grep -ohE "$tag_re" -- "$@" | sort -u)"
    exit "$found" ;;
  *) usage ;;
esac
