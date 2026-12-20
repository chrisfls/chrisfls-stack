#!/usr/bin/env bash
# Write each index skill of a plugin from its template.
#
# An index skill routes the agent to the skills that join it. Its source is
# templates/<name>/SKILL.md, and this script writes skills/<name>/SKILL.md from it,
# replacing two placeholders:
#   {{index}}     one line per skill that joins it: "- [[skill:<skill>]]: <description>" for a hidden
#                 skill, or "- `<plugin>:<skill>`: <description>" for a listed one
#   {{triggers}}  each joining skill's trigger, without its leading "when" and final period,
#                 joined with "; ", and with "or " before the last. Write "Use when {{triggers}}."
#                 The trigger is the skill's "index-trigger:", or else its description after "Use".
# A skill joins an index with these lines in its frontmatter:
#   metadata:
#     index: <index skill name>
#     index-trigger: when <a shorter trigger, for the index's description>   (optional)
# An index that no skill joins yet, such as a new layer plugin's, is left unwritten. Once written, an index
# that no skill joins fails.
# An index skill's description may be at most 1024 characters, the Agent Skills limit. Past it,
# this script fails: give the longest triggers a shorter index-trigger.
# Every skill lives in skills/<name>, which check-placement.sh checks.
# A vendored skill, which cannot be edited, joins with a row in vendor/index.tsv instead:
#   <skill> TAB <index skill name> TAB <description, in the form "Use when ..."> [TAB <index trigger>]
# Never edit a generated SKILL.md by hand. Edit its template, and run this script again.
#
# Usage: skill-index.sh [--check] [plugin root]
#   --check  change nothing; print each index skill that is out of date and exit 1
# The plugin root defaults to the current directory. A folder with no
# .claude-plugin/plugin.json is not a plugin, and is skipped. Reads no environment variables.
set -euo pipefail

check=0
[[ "${1:-}" == --check ]] && { check=1; shift; }
root="$(cd "${1:-.}" && pwd)"
manifest="$root/.claude-plugin/plugin.json"
[[ -f "$manifest" ]] || exit 0
plugin="$(sed -n 's/.*"name":[[:space:]]*"\([^"]*\)".*/\1/p' "$manifest" | head -n 1)"
if [[ -z "$plugin" ]]; then
  echo "skill-index: no name in $manifest" >&2
  exit 2
fi
self="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"

# Print the frontmatter of a SKILL.md, without its --- lines.
frontmatter() {
  awk 'NR == 1 && $0 != "---" { exit } NR > 1 && $0 == "---" { exit } NR > 1 { print }' "$1"
}

description() {
  local value
  value="$(frontmatter "$1" | sed -n 's/^description:[[:space:]]*//p' | head -n 1)"
  value="${value#[\"\']}"
  value="${value%[\"\']}"
  if [[ -z "$value" || "$value" == [\>\|]* ]]; then
    echo "skill-index: ${1#"$root"/} needs a one-line description" >&2
    exit 2
  fi
  printf '%s' "$value"
}

# Print the value of key $2 under "metadata:".
metadata() {
  frontmatter "$1" | awk -v key="$2" '
    /^metadata:[[:space:]]*$/ { inside = 1; next }
    inside && /^[^[:space:]]/ { inside = 0 }
    inside && $1 == key ":" { sub(/^[[:space:]]+[^:]+:[[:space:]]*/, ""); print; exit }'
}

# Print "<skill> TAB <description> TAB <trigger>" for each skill that joins index $1, sorted by skill.
members() {
  local file name text trigger
  {
    while IFS= read -r file; do
      [[ "$(metadata "$file" index)" == "$1" ]] || continue
      name="$(basename "$(dirname "$file")")"
      text="$(description "$file")"
      trigger="$(metadata "$file" index-trigger)"
      printf '%s\t%s\t%s\n' "$name" "$text" "${trigger:-${text#Use }}"
    done < <(find "$root/skills" -name SKILL.md -type f 2>/dev/null)
    if [[ -f "$root/vendor/index.tsv" ]]; then
      awk -F '\t' -v index_name="$1" '$1 !~ /^#/ && $2 == index_name { t = ($4 != "") ? $4 : $3; sub(/^Use /, "", t); print $1 "\t" $3 "\t" t }' "$root/vendor/index.tsv"
    fi
  } | sort
}

stale=0
for template in "$root"/templates/*/SKILL.md; do
  [[ -e "$template" ]] || continue
  name="$(basename "$(dirname "$template")")"
  target="$root/skills/$name/SKILL.md"

  index=""
  triggers=()
  while IFS=$'\t' read -r skill text trigger; do
    [[ -n "$skill" ]] || continue
    file="$root/skills/$skill/SKILL.md"
    if [[ ! -f "$file" ]]; then
      echo "skill-index: $skill joins $name but has no skills/$skill/SKILL.md" >&2
      exit 2
    fi
    if grep -Eq '^disable-model-invocation:[[:space:]]*true[[:space:]]*$' <<<"$(frontmatter "$file")"; then
      index+="- [[skill:$skill]]: $text"$'\n'
    else
      index+="- \`$plugin:$skill\`: $text"$'\n'
    fi
    triggers+=("${trigger%.}")
  done < <(members "$name")
  if [[ -z "$index" ]]; then
    [[ -e "$target" ]] || continue
    echo "skill-index: no skill joins $name" >&2
    exit 2
  fi

  joined=""
  if grep -qF '{{triggers}}' "$template"; then
    for i in "${!triggers[@]}"; do
      if [[ "${triggers[$i]}" != when\ * ]]; then
        echo "skill-index: $name lists triggers, so each trigger it lists must start with \"when\": ${triggers[$i]}" >&2
        exit 2
      fi
      trigger="${triggers[$i]#when }"
      if ((i == 0)); then
        joined="$trigger"
      elif ((i == ${#triggers[@]} - 1)); then
        joined+="; or $trigger"
      else
        joined+="; $trigger"
      fi
    done
  fi

  new=""
  dashes=0
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" == '{{index}}' ]]; then
      new+="$index"
      continue
    fi
    line="${line//'{{triggers}}'/$joined}"
    new+="$line"$'\n'
    if [[ "$line" == --- ]] && ((++dashes == 2)); then
      new+=$'\n'"<!-- Generated from templates/$name/SKILL.md by skill-index.sh. Edit the template, not this file. -->"$'\n'
    fi
  done <"$template"

  length="$(printf '%s' "$new" | awk 'NR > 1 && /^---$/ { exit } /^description:/ { sub(/^description:[[:space:]]*/, ""); print length($0); exit }')"
  if ((${length:-0} > 1024)); then
    echo "skill-index: $name's description has $length characters, past the limit of 1024; give the longest triggers a shorter index-trigger" >&2
    exit 2
  fi

  if [[ -f "$target" ]] && cmp -s <(printf '%s' "$new") "$target"; then continue; fi
  if ((check)); then
    echo "skills/$name/SKILL.md: the index skill is out of date; run $self $root"
    stale=1
  else
    mkdir -p "$(dirname "$target")"
    printf '%s' "$new" >"$target"
    echo "skill-index: wrote skills/$name/SKILL.md"
  fi
done
exit "$stale"
