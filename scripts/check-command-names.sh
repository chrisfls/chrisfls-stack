#!/usr/bin/env bash
# Check that no skill of a plugin has the name of a built-in command of a harness the stack supports. Typing the
# name there runs the built-in command, and never the skill. Harnesses add commands over time, so a name that was
# free can be taken later.
#
# It reads each harness's own list from the web: the documentation of Claude Code and Antigravity, and the source of
# Codex and OpenCode 2. Amp has no slash commands: its palette shows the plugin's name beside each entry. A command
# that Claude Code or Antigravity does not document is missed.
#
# Usage: check-command-names.sh [--weekly] [plugin root]
#   --weekly  do nothing when a check of the same names passed in the last 7 days. check-sync.sh --fetch runs it so.
# The plugin root defaults to the current directory.
#
# Prints one line per clash. It exits 1 when one is a command, 0 when every list was read and there is none. A clash of
# a skill with user-invocable: false is only a note, because nobody types that name. Exits 2,
# with no clash, when it could not read a list, because there is no network or the page moved or changed.
# Needs curl. Environment: HOME, where .local/state/chrisfls-stack/command-names/ notes each pass.
set -uo pipefail

weekly=0
[[ "${1:-}" != --weekly ]] || { weekly=1; shift; }
root="$(cd "${1:-.}" && pwd)" || exit 2
names="$(find "$root/skills" -name SKILL.md -type f 2>/dev/null | sed 's|/SKILL\.md$||; s|.*/||' | sort -u)"
[[ -n "$names" ]] || exit 0
passes="$HOME/.local/state/chrisfls-stack/command-names"
pass="$passes/$(cksum <<<"$names" | cut -d ' ' -f 1)"
((!weekly)) || [[ -z "$(find "$pass" -mtime -7 2>/dev/null)" ]] || exit 0

# Print the commands that a page names as `/name`.
documented() { grep -oE '`/[a-z][a-z0-9-]*' | cut -c 3-; }
# Print the commands of Codex's enum: each variant in kebab case, and the names that an attribute gives it.
codex_enum() {
  awk '/^pub enum SlashCommand/ { inside = 1; next } inside && /^}/ { exit } inside' | grep -v '^ *//' |
    grep -oE '"[a-z][a-z0-9-]*"|^ *[A-Z][A-Za-z]*,' | tr -d '", ' |
    sed -E 's/([a-z])([A-Z])/\1-\2/g' | tr '[:upper:]' '[:lower:]'
}
# Print the commands of OpenCode's interface: each slash: { name: "x", aliases: ["y"] }, on one line or more.
opencode_source() {
  tr -s '[:space:]' ' ' | grep -oE 'slash: \{ name: "[^}]*' | sed 's/^slash: { name: //' | grep -oE '"[a-z][a-z0-9-]*"' | tr -d '"'
}

status=0
check() { # harness, reader, least number of commands a good list has, url...
  local harness="$1" reader="$2" least="$3" url page list="" taken
  shift 3
  for url in "$@"; do
    if ! page="$(curl -fsSL --max-time 20 "$url" 2>/dev/null)"; then
      echo "check-command-names: cannot read $url, so the names were not checked against $harness" >&2
      ((status)) || status=2
      return
    fi
    list+="$("$reader" <<<"$page")"$'\n'
  done
  list="$(sort -u <<<"$list" | sed '/^$/d')"
  if (($(wc -l <<<"$list") < least)); then
    echo "check-command-names: found too few commands of $harness at $*, so the page changed; fix its entry in this script" >&2
    ((status)) || status=2
    return
  fi
  while IFS= read -r taken; do
    [[ -n "$taken" ]] || continue
    if grep -Eq '^user-invocable:[[:space:]]*false[[:space:]]*$' "$root/skills/$taken/SKILL.md"; then
      echo "note: skills/$taken: $harness has a built-in /$taken, but the skill is no command"
      continue
    fi
    echo "skills/$taken: $harness has a built-in /$taken, which runs in place of the skill; rename the skill"
    status=1
  done < <(comm -12 <(echo "$names") <(echo "$list"))
}
check "Claude Code" documented 60 https://code.claude.com/docs/en/commands.md
check Codex codex_enum 40 https://raw.githubusercontent.com/openai/codex/main/codex-rs/tui/src/slash_command.rs
check Antigravity documented 30 https://antigravity.google/docs/slash-commands.md https://antigravity.google/docs/cli/reference.md
opencode=https://raw.githubusercontent.com/anomalyco/opencode/v2/packages/tui/src
check OpenCode opencode_source 20 "$opencode/app.tsx" "$opencode/routes/session/index.tsx" "$opencode/component/prompt/index.tsx"

if ((status == 0)); then mkdir -p "$passes" && touch "$pass"; fi
exit "$status"
