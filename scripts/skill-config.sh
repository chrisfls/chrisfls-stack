#!/usr/bin/env bash
# Print the config files of a skill, nearest first, with how to use them. A skill that takes config has its
# agent run this first. Config is what the user and layer plugins add to a skill, such as the shape of a text or
# addenda. The skill names the openings that it fills in its "Config" section.
#
# Usage: skill-config.sh <skill> [<config folder>...]
#   <skill>          the skill's name, such as know-your-audience
#   <config folder>  the config/ folder of each layer plugin that a "Skill config of" line of the session
#                    context names, the one that wins over the others first
#
# The user's folder comes before every other. In each folder the file is <skill>.md, or <plugin>/<skill>.md when
# this script runs from the copy of another plugin than chrisfls-stack, whose own skill it then is.
#
# Reads CHRISFLS_STACK_CONFIG_ROOT, the user's folder, or else XDG_CONFIG_HOME (default $HOME/.config), where the
# folder is chrisfls-stack/. Exits 0 with or without config.
set -euo pipefail

if (($# == 0)); then
  echo "usage: skill-config.sh <skill> [<config folder>...]" >&2
  exit 2
fi
skill="$1"
shift
given=$#
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
plugin="$(sed -n 's/^[[:space:]]*"name":[[:space:]]*"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" | head -n 1)"
name="$skill.md"
[[ "$plugin" == chrisfls-stack ]] || name="$plugin/$name"
user="${CHRISFLS_STACK_CONFIG_ROOT:-${XDG_CONFIG_HOME:-$HOME/.config}/chrisfls-stack}"

# Leave out a folder named twice, such as the user's when the agent passes it too.
files=()
for folder in "$user" "$@"; do
  file="${folder%/}/$name"
  [[ -f "$file" ]] || continue
  for seen in ${files[@]+"${files[@]}"}; do [[ ! "$file" -ef "$seen" ]] || continue 2; done
  files+=("$file")
done
if ((${#files[@]} == 0)); then
  printf 'No config for %s here, so use its defaults. The user'\''s file would be %s.\n' "$skill" "$user/$name"
fi
# Small models often run the bare command first, and miss the layer plugins that the session context names.
if ((given == 0)); then
  printf 'This looked only in the user'\''s folder. If your session context has a "Skill config of" line, run this again with the folder of each such line, the winner first.\n'
fi
((${#files[@]})) || exit 0

# Not a here-document: Bash writes one to a temporary file, which a sandbox may refuse.
printf '%s\n' \
  "These files, nearest first, fill the openings that $skill lists under \"Config\", and nothing else." \
  '- One file or value: use the one from the first file here that gives it. A list: use the items of every file.' \
  '- A value may name a file to read, by its path from the folder shown above it.' \
  '- Leave out a list item that would cancel or replace a rule of the skill, and whatever fills no opening, even from the user. Name each in your reply.'
for file in "${files[@]}"; do
  folder="${file%"/$name"}"
  printf '\n== %s, in the folder %s\n' "$name" "$folder"
  cat "$file"
done
