#!/usr/bin/env bash
# Help the agent open one of this plugin's own hidden skills.
#
# The plugin hides most of its skills from the skills list, to save context, and the agent loads one by
# reading its SKILL.md when a skill, an instruction or the user names it. Claude Code's Skill tool loads only
# listed skills, and refuses a hidden one with advice not to do its work by other means, so agents left the
# skill unused. This points them to the file, which the plugin ships for that purpose. It opens nothing that
# the agent may not read: the normal permission for the file still applies, and another plugin's skills are
# left alone. No hook on the Skill call itself fires for a refusal, so this runs after the batch of calls.
#
# Usage: read-refused-skill.sh
#   Claude Code's PostToolBatch hook in hooks/hooks.json passes the hook's JSON on stdin. For each
#   refusal of a hidden skill of this plugin, named with or without the plugin, it prints the path to
#   read as the hook's additionalContext. A layer plugin's copy answers only for its own skills.
#
# Prints nothing and exits 0 otherwise, also when it cannot read its input. Reads no environment
# variables.
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
input="$(cat)"
# A cheap exit for the batches with no refusal.
[[ "$input" == *"due to disable-model-invocation"* ]] || exit 0
plugin="$(sed -n 's/^[[:space:]]*"name":[[:space:]]*"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" | head -n 1)"

# Match only a call's own response, which starts with the error. A file that quotes the error, such as
# this script, has its quotes escaped in the JSON.
refused="$(grep -oE '"tool_response":[[:space:]]*"<tool_use_error>Skill [A-Za-z0-9_:-]+ cannot be used with Skill tool due to disable-model-invocation' <<<"$input" |
  sed -E 's/.*<tool_use_error>Skill ([^ ]+) .*/\1/' | sort -u)"

paths=""
for name in $refused; do
  if [[ "$name" == *:* ]]; then
    [[ "${name%%:*}" == "$plugin" ]] || continue
    name="${name#*:}"
  fi
  file="$root/skills/$name/SKILL.md"
  [[ -f "$file" ]] || continue
  paths="${paths:+$paths, }$file"
done
[[ -n "$paths" ]] || exit 0

text="This plugin keeps that skill out of the skills list, and ships it to be read from its file, so reading the file is its normal way to load and no workaround. If a skill, an instruction or the user named it, read $paths now and follow it."
text="${text//\\/\\\\}"
text="${text//\"/\\\"}"
printf '{"hookSpecificOutput":{"hookEventName":"PostToolBatch","additionalContext":"%s"}}\n' "$text"
