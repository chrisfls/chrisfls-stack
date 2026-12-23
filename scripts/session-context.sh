#!/usr/bin/env bash
# Print the context that each session of this plugin starts with.
# Skills name a hidden skill as [[skill:<name>]], and the first line defines that form.
# Claude Code's SessionStart hook, which Codex also runs from hooks/hooks.json, runs it with no
# argument: it prints that the form means reading skills/<name>/SKILL.md by path, because Claude
# Code's Skill tool refuses hidden skills and Codex leaves them out of the skills list, then the
# plugin's session-context.md, if any. Every skill lives in skills/<name>, so the path follows from
# the name. check-placement.sh fails for a skill that lives anywhere else. Antigravity's hook,
# in hooks.json, runs it with "antigravity": it prints the same text as one system message of the
# JSON that Antigravity's hooks return. The Amp adapter runs it with "amp": it
# prints that the form means loading the skill with Amp's skill tool, though the model's skills list
# leaves it out, then session-context.md. In each harness, a plugin with a config/ folder also gets a
# line that names the folder and the plugins whose config it wins over. A skill with a Config section
# has the agent pass that folder to skill-config.sh.
#
# Usage: session-context.sh [antigravity | amp [<config folder>]]
#
# In Amp the line names <config folder>, by default the link that the Amp adapter keeps to the config/ of the
# version that runs. Amp gives each version of a published plugin a folder of its own, and the user may have
# saved this output in Amp's user-level AGENTS.md, so a path into a version would go stale there.
#
# Reads XDG_CACHE_HOME and HOME, only for that default. Prints nothing when there is nothing to say.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
plugin="$(sed -n 's/^[[:space:]]*"name":[[:space:]]*"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" | head -n 1)"
mode="${1:-}"
amp_config="${2:-}"

context() {
  # Not a pipe: grep -q exits at the first match, and pipefail turns skills.sh's SIGPIPE into a failure.
  local skills
  skills="$("$root/scripts/skills.sh")"
  if grep -q $'\thidden\t' <<<"$skills"; then
    if [[ "$mode" == amp ]]; then
      # Without this, Amp's model takes a skill missing from its list for one that is not installed.
      cat <<TEXT
\`[[skill:<name>]]\` in a skill, or a hidden skill \`$plugin:<name>\`, means: load \`$plugin:<name>\` with the skill tool, though your skills list leaves it out.
TEXT
    else
      # Give the full path: a small model given a glob such as skills/**/<name>/ drops the **/.
      cat <<TEXT
\`[[skill:<name>]]\` in a skill, or a \`$plugin:<name>\` missing from your skills list, is a hidden skill of whichever plugin has it: read \`$root/skills/<name>/SKILL.md\` and follow it, never through the Skill tool. Read one only where a skill or an instruction names it. Give a subagent that needs one its path.
TEXT
    fi
  fi
  if [[ -d "$root/config" ]]; then
    # A plugin wins over those it depends on. Each plugin's hook runs on its own, so the lines come in any
    # order, and a small model took a line's place for its rank until the line itself said what it wins over.
    local below folder="$root/config"
    if [[ "$mode" == amp ]]; then
      folder="${amp_config:-${XDG_CACHE_HOME:-$HOME/.cache}/amp/plugin-cache/$plugin/config}"
    fi
    below="$(tr -d '\n' <"$root/.claude-plugin/plugin.json" |
      sed -n 's/.*"dependencies"[[:space:]]*:[[:space:]]*\[\([^]]*\)\].*/\1/p' |
      tr ',' '\n' | sed -n 's/^[^"]*"\([^"@]*\).*/`\1`/p' | paste -sd ',' - | sed 's/,/, /g')"
    printf 'Skill config of `%s`%s: `%s`.\n' "$plugin" "${below:+, which wins over that of $below}" "$folder"
  fi
  if [[ -f "$root/session-context.md" ]]; then
    cat "$root/session-context.md"
  fi
}

if [[ "$mode" != antigravity ]]; then
  context
  exit 0
fi

# Antigravity reads a hook's stdout as JSON. Escape the text as a JSON string: it holds no control
# characters other than newlines and tabs.
text="$(context)"
[[ -n "$text" ]] || exit 0
text="${text//\\/\\\\}"
text="${text//\"/\\\"}"
text="${text//$'\t'/\\t}"
text="${text//$'\n'/\\n}"
printf '{"injectSteps":[{"systemMessage":{"systemMessage":"%s"}}]}\n' "$text"
