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
# leaves it out, then session-context.md. Prints nothing when there is nothing to say.
# In a project that has a panel, one more line sends the agent to the panel skill. No other text
# that an agent gets mentions the panel, so it costs nothing where there is none. The Amp adapter asks
# for that line alone, with "amp-panel <folder>", for the project's folder of each thread, because the
# text of "amp" is the same in every project and may already be in Amp's user-level AGENTS.md.
# Reads the environment variables of panel.sh.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
plugin="$(sed -n 's/^[[:space:]]*"name":[[:space:]]*"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" | head -n 1)"
mode="${1:-}"

panel() {
  local folder="$PWD" found skill="read \`$root/skills/panel/SKILL.md\`"
  [[ -x "$root/scripts/panel.sh" ]] || return 0
  # Antigravity runs the hook from the plugin's folder, and names the project's on stdin.
  [[ "$mode" != antigravity ]] || folder="$(jq -r '.workspacePaths[0] // empty' 2>/dev/null)" || return 0
  if [[ "$mode" == amp-panel ]]; then
    folder="${1:-/}"
    skill="load \`$plugin:panel\` with the skill tool, though your skills list leaves it out,"
  fi
  found="$(cd "${folder:-/}" 2>/dev/null && "$root/scripts/panel.sh" where 2>/dev/null)" || return 0
  cat <<TEXT
This project has a panel beside the chat, at ${found#*: }. When you have a question for the user, or work you did for them to review, first $skill and follow it in place of \`$plugin:tldr-digest\` and \`$plugin:hold-your-questions\`, which you never read then, even when a mode names them. A plain answer needs neither.
TEXT
}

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
  if [[ -f "$root/session-context.md" ]]; then
    cat "$root/session-context.md"
  fi
  [[ "$mode" == amp ]] || panel
}

if [[ "$mode" == amp-panel ]]; then
  panel "${2:-}"
  exit 0
fi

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
