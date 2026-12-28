#!/usr/bin/env bash
# List the plugin's skills, one per line: name, "hidden" or "listed", "command" or "none", then the
# skill's folder relative to the plugin root, separated by tabs. A skill is hidden when its frontmatter
# sets `disable-model-invocation: true`, and is a command unless it sets `user-invocable: false`.
# Every skill lives in skills/<name>; check-placement.sh checks it.
# One awk reads every file, because each session waits for this script, once per installed plugin.
# Exits 1 when a skill has no frontmatter, or its `name` differs from its folder name.
# Reads no environment variables.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# The root goes through the environment, because awk -v would change a backslash in it.
SKILLS_ROOT="$root" awk '
  BEGIN { root = ENVIRON["SKILLS_ROOT"] "/" }
  {
    file = $0
    folder = substr(file, length(root) + 1)
    sub(/\/SKILL\.md$/, "", folder)
    dir = folder
    sub(/.*\//, "", dir)
    if ((getline line < file) <= 0 || line != "---") {
      close(file)
      print "skills: " folder "/SKILL.md has no frontmatter" > "/dev/stderr"
      status = 1
      next
    }
    name = ""; named = 0; visibility = "listed"; command = "command"
    while ((getline line < file) > 0 && line != "---") {
      if (!named && line ~ /^name:/) {
        named = 1
        name = line
        sub(/^name:[[:space:]]*/, "", name)
        gsub(/["\047]/, "", name)
      }
      if (line ~ /^disable-model-invocation:[[:space:]]*true[[:space:]]*$/) visibility = "hidden"
      if (line ~ /^user-invocable:[[:space:]]*false[[:space:]]*$/) command = "none"
    }
    close(file)
    if (name != dir) {
      print "skills: " folder "/SKILL.md is named \047" name "\047, not \047" dir "\047" > "/dev/stderr"
      status = 1
      next
    }
    print name "\t" visibility "\t" command "\t" folder
  }
  END { exit status }
' < <(find "$root/skills" -name SKILL.md -type f 2>/dev/null | sort)
