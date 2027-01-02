#!/usr/bin/env bash
# Draw docs/skill-map.svg, the map of how an agent finds each skill: from what it sees when a session
# starts, through the skills that name other skills, to the last one. docs/How-skills-load.md shows it.
#
# Usage: skill-map.sh [--check] [plugin root]
#   --check  change nothing; exit 1 when the map is out of date, and 0 when it is current or there is none
# The plugin root defaults to the current directory.
#
# A skill names another one where a Markdown file in its folder says [[skill:<name>]] or <plugin>:<name>.
# Each skill is drawn once, as few steps from the start as its names allow. The agent starts with the
# listed skills and the ones that session-context.md names. What it cannot reach from there is drawn
# under the commands that you start yourself.
# Exits 1 when nothing names a hidden skill that is no command, because no agent would ever find it,
# when a skill is more than three steps from the start, because the map has no column for it, and when
# skills.sh fails.
# Reads no environment variables.
set -euo pipefail

check=0
if [[ "${1:-}" == --check ]]; then check=1; shift; fi
[[ "${1:-}" != -* ]] || { echo "skill-map: unknown option $1" >&2; exit 2; }
root="$(cd "${1:-.}" && pwd)"
map="$root/docs/skill-map.svg"
((check)) && [[ ! -f "$map" ]] && exit 0

plugin="$(sed -n 's/^  "name": *"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" | head -n 1)"
[[ -n "$plugin" ]] || { echo "skill-map: no name in .claude-plugin/plugin.json" >&2; exit 2; }

# One line per name: the skill that names, or "." for the session context, a tab, and the skill it names.
names() { # skill-or-dot path
  { grep -rhoE --include='*.md' "(\[\[skill|$plugin):[a-z0-9-]+" "$2" || true; } | sed "s/.*:/$1	/"
}

skills="$("$root/scripts/skills.sh")" || exit 1

draw() {
  {
    LC_ALL=C sort <<<"$skills" | awk -F'\t' '{ print "skill\t" $1 "\t" $2 "\t" $3 }'
    [[ ! -f "$root/session-context.md" ]] || names . "$root/session-context.md" | sed 's/^/name	/'
    for folder in "$root"/skills/*/; do
      names "$(basename "$folder")" "$folder" | sed 's/^/name	/'
    done
  } | LC_ALL=C awk -F'\t' '
    $1 == "skill" { skill[++n] = $2; known[$2] = 1; listed[$2] = $3 == "listed"; command[$2] = $4 == "command" }
    $1 == "name" && $2 != $3 { times[$2, $3]++ }

    # Give each skill its step from the roots of one tree, and the skill one step nearer that names it most.
    function walk(tree, step,   i, j, a, b, found) {
      do {
        found = 0
        for (i = 1; i <= n; i++) {
          b = skill[i]
          if (b in at) continue
          for (j = 1; j <= n; j++) {
            a = skill[j]
            if (times[a, b] && (a in at) && at[a] == step && in_tree[a] == tree && times[a, b] > times[parent[b], b]) parent[b] = a
          }
        }
        for (i = 1; i <= n; i++) {
          b = skill[i]
          if (!(b in at) && parent[b] != "") { at[b] = step + 1; in_tree[b] = tree; found = 1 }
        }
        step++
      } while (found)
    }
    function start(name, tree) { at[name] = 1; in_tree[name] = tree; root_of[tree, ++roots[tree]] = name }

    # Put a skill beside the middle of the skills under it, and each skill with none on a row of its own.
    function place(name, color,   i, first, last) {
      hue[name] = color
      for (i = 1; i <= n; i++) if (parent[skill[i]] == name) {
        last = place(skill[i], color)
        if (first == "") first = last
      }
      if (first == "") { y[name] = row; row += 30 } else y[name] = int((first + last) / 2)
      return y[name]
    }
    function wide(name) { return int(length(name) * 7.8 + 24) }
    function line(x1, y1, x2, y2, color, opacity, width) {
      printf "<path d=\"M%d %dC%d %d %d %d %d %d\" stroke=\"%s\" stroke-opacity=\"%s\" stroke-width=\"%s\"/>\n", \
        x1, y1, int((x1 + x2) / 2), y1, int((x1 + x2) / 2), y2, x2, y2, color, opacity, width
    }
    function text(x, y, class, words) { printf "<text x=\"%d\" y=\"%d\" class=\"%s\">%s</text>\n", x, y, class, words }
    function pill(name, x, y, color, kind) {
      printf "<rect x=\"%d\" y=\"%d\" width=\"%d\" height=\"24\" rx=\"12\" ", x, y - 12, wide(name)
      if (kind == "listed") printf "fill=\"%s\"/>", color
      else if (kind == "command") printf "fill=\"#111831\" stroke=\"%s\" stroke-width=\"1.5\"/>", color
      else printf "fill=\"#1f2947\"/>"
      text(x + 12, y + 4, (kind == "listed" ? "on" : "off"), name)
    }
    function kind(name) { return (listed[name] ? "listed" : (command[name] ? "command" : "hidden")) }
    # Who starts a tree, in a pool of light, with a line to each skill that it starts from.
    function starter(tree, word,   i, top, bottom, middle) {
      top = y[root_of[tree, 1]]; bottom = y[root_of[tree, roots[tree]]]; middle = int((top + bottom) / 2)
      printf "<circle cx=\"48\" cy=\"%d\" r=\"%d\" fill=\"url(#light)\"/>\n", middle, (tree == 1 ? 420 : 170)
      for (i = 1; i <= roots[tree]; i++) line(16 + wide(word), middle, column[1], y[root_of[tree, i]], "#ffe2a8", ".55", "1.3")
      pill(word, 16, middle, "#ffe2a8", "listed")
    }

    END {
      split("116 352 604 820", column, " ")
      colors = split("#7cc4ff #5eead4 #c4b5fd #fda4af #fcd34d #86efac #f9a8d4 #fdba74 #a5b4fc #67e8f9", color, " ")

      for (i = 1; i <= n; i++) if (listed[skill[i]] || times[".", skill[i]]) start(skill[i], 1)
      walk(1, 1)
      # Of the rest, you start the commands that no other one of the rest names.
      for (i = 1; i <= n; i++) if (!(skill[i] in at) && command[skill[i]]) {
        named = 0
        for (j = 1; j <= n; j++) if (!(skill[j] in at) && times[skill[j], skill[i]]) named = 1
        if (!named) mine[++m] = skill[i]
      }
      for (i = 1; i <= m; i++) start(mine[i], 2)
      walk(2, 1)
      # Commands that only name each other: start the first one.
      for (i = 1; i <= n; i++) if (!(skill[i] in at) && command[skill[i]]) { start(skill[i], 2); walk(2, 1) }
      for (i = 1; i <= n; i++) {
        if (!(skill[i] in at)) { print "skill-map: no agent finds " skill[i] ": name it in a skill or in session-context.md" > "/dev/stderr"; lost = 1 }
        else if (at[skill[i]] > 4) { print "skill-map: " skill[i] " is more than three steps from the start, and the map has no column for it: name it in a nearer skill, or add a column" > "/dev/stderr"; lost = 1 }
      }
      if (lost) exit 1

      row = 176
      for (i = 1; i <= roots[1]; i++) { place(root_of[1, i], color[(i - 1) % colors + 1]); row += 8 }
      split_at = row + 6
      row += 84
      for (i = 1; i <= roots[2]; i++) { place(root_of[2, i], color[(i - 1) % colors + 1]) }
      height = row + 44

      printf "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 1040 %d\" width=\"1040\" height=\"%d\" role=\"img\" aria-labelledby=\"title\">\n", height, height
      print "<!-- Generated by scripts/skill-map.sh. Run it again instead of editing this file. -->"
      print "<title id=\"title\">How an agent finds each skill, step by step, from what it sees at the start of a session</title>"
      print "<defs>"
      print "<linearGradient id=\"night\"><stop stop-color=\"#1a2342\"/><stop offset=\".55\" stop-color=\"#101730\"/><stop offset=\"1\" stop-color=\"#0a0f20\"/></linearGradient>"
      print "<radialGradient id=\"light\"><stop stop-color=\"#ffe2a8\" stop-opacity=\".34\"/><stop offset=\".45\" stop-color=\"#ffe2a8\" stop-opacity=\".09\"/><stop offset=\"1\" stop-color=\"#ffe2a8\" stop-opacity=\"0\"/></radialGradient>"
      printf "<clipPath id=\"card\"><rect width=\"1040\" height=\"%d\" rx=\"20\"/></clipPath>\n", height
      print "</defs>"
      print "<style>"
      print "text{font-family:ui-sans-serif,system-ui,-apple-system,\"Segoe UI\",Helvetica,Arial,sans-serif;fill:#e8edfb}"
      print ".on,.off{font:13px ui-monospace,SFMono-Regular,Menlo,Consolas,\"Liberation Mono\",monospace}.on{fill:#0a0f20;font-weight:600}"
      print ".title{font-size:26px;font-weight:700}.head{font-size:14px;font-weight:600}.note{font-size:13px;fill:#a9b4d0}"
      print "</style>"
      print "<g clip-path=\"url(#card)\" fill=\"none\">"
      printf "<rect width=\"1040\" height=\"%d\" fill=\"url(#night)\"/>\n", height
      starter(1, "agent")
      starter(2, "you")
      printf "<path d=\"M32 %dH1008\" stroke=\"#a9b4d0\" stroke-opacity=\".25\"/>\n", split_at

      text(32, 50, "title", "How an agent finds each skill")
      text(32, 74, "note", "It knows the first column when a session starts. Each skill further right stays hidden until one on its left names it.")
      split("Known from the start|One step away|Two steps away|Three steps away", head, "|")
      for (i = 1; i <= 4; i++) text(column[i], 134, "head", head[i])
      text(column[1], split_at + 36, "head", "Found only when you start them")

      # The other names of a skill from one step nearer, then the line it is placed by, then the skills.
      for (i = 1; i <= n; i++) for (j = 1; j <= n; j++) {
        a = skill[i]; b = skill[j]
        if (times[a, b] && at[b] == at[a] + 1 && in_tree[a] == in_tree[b] && parent[b] != a)
          line(column[at[a]] + wide(a), y[a], column[at[b]], y[b], hue[a], ".3", "1")
      }
      for (i = 1; i <= n; i++) if ((a = parent[skill[i]]) != "")
        line(column[at[a]] + wide(a), y[a], column[at[skill[i]]], y[skill[i]], hue[a], ".8", "1.6")
      for (i = 1; i <= n; i++) pill(skill[i], column[at[skill[i]]], y[skill[i]], hue[skill[i]], kind(skill[i]))

      pill("listed", 750, 46, "#ffe2a8", "listed")
      pill("command", 830, 46, "#ffe2a8", "command")
      pill("hidden", 918, 46, "#ffe2a8", "hidden")
      print "</g>"
      print "</svg>"
    }
  '
}

new="$(draw)"
if ((check)); then
  [[ "$new" == "$(cat "$map")" ]] && exit 0
  echo "docs/skill-map.svg: out of date; run scripts/skill-map.sh and commit it"
  exit 1
fi
mkdir -p "$root/docs"
printf '%s\n' "$new" >"$map"
