#!/usr/bin/env bash
# Create a layer plugin: a plugin, in a Git repository of its own, that builds on chrisfls-stack or on
# another layer plugin, its base.
#
# In <folder>, a new folder or a Git repository with no commit and no file, it:
#   - adds the base as a Git submodule at vendor/<base>, where <base> is the last part of the base's
#     URL without .git, with every submodule inside it, each on its default branch when that branch
#     holds the commit its parent records;
#   - writes .claude-plugin/plugin.json, which depends on the base, and .claude-plugin/marketplace.json,
#     which allows dependencies on the base's marketplace and on every marketplace the base allows.
#     Claude Code installs a dependency's own dependencies, but only from marketplaces that the
#     marketplace of the plugin being installed allows;
#   - writes .codex-plugin/plugin.json, .antigravity-plugin/plugin.json and the root hooks.json;
#   - copies the harness adapter with install-adapter.sh, and links the repository skills of every
#     layer below with link-repository-skills.sh, both from the chrisfls-stack under vendor/<base>;
#   - writes templates/<index>/SKILL.md, the layer plugin's index skill, which skill-index.sh writes into
#     skills/ once a skill joins it;
#   - writes AGENTS.md, which imports the base's, CLAUDE.md, which imports AGENTS.md, and the
#     repository skill .agents/skills/commit-<name>, which commits and pushes a change from the
#     innermost repository outward;
#   - sets push.recurseSubmodules to on-demand in the layer plugin's Git configuration, and stages every
#     file. It commits nothing.
# The layer plugin's name is <folder>'s name, because Amp names a plugin after its folder. It is lowercase
# letters, digits and dashes.
#
# Usage: create-layer-plugin.sh [--index <name>] [--description <text>] <folder> <base Git URL>
#   --index        the name of the layer plugin's index skill; by default the layer plugin's name
#   --description  the layer plugin's description in its manifests
# Exits 1 when it refuses, such as when <folder> holds a file, or the base is not a plugin.
# Needs Bash and Git. Reads no environment variables.
set -euo pipefail

usage() { sed -n 's/^# Usage: /Usage: /p' "${BASH_SOURCE[0]}" >&2; exit 1; }
started=""
fail() {
  echo "create-layer-plugin: $*" >&2
  [[ -z "$started" ]] || echo "create-layer-plugin: $folder now holds part of a layer plugin; delete it, or use a new folder, before trying again" >&2
  exit 1
}

index="" description=""
while (($#)); do
  case "$1" in
    --index) index="${2:-}"; shift 2 || usage ;;
    --description) description="${2:-}"; shift 2 || usage ;;
    -*) usage ;;
    *) break ;;
  esac
done
(($# == 2)) || usage
folder="$1" url="$2"

name="$(basename "$folder")"
index="${index:-$name}"
for value in "$name" "$index"; do
  [[ "$value" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || fail "'$value' is not a name of lowercase letters, digits and dashes"
done
base="$(basename "${url%/}")"
base="${base%.git}"
[[ -n "$base" && "$base" != "$name" ]] || fail "the base's URL must end in a name other than '$name'"

mkdir -p "$folder"
cd "$folder"
if [[ -n "$(find . -mindepth 1 -maxdepth 1 ! -name .git -print -quit)" ]]; then
  fail "$folder holds files; give a new folder or an empty repository"
fi
if [[ ! -d .git ]]; then
  started=1
  git init -q || fail "git init failed"
fi
[[ "$(git rev-parse --show-toplevel 2>/dev/null)" == "$(pwd -P)" ]] || fail "$folder/.git is not a Git repository"
git rev-parse -q --verify HEAD >/dev/null && fail "$folder already has commits"

started=1
git submodule --quiet add "$url" "vendor/$base"
git submodule --quiet update --init --recursive "vendor/$base"
# Git checks submodules out on a detached HEAD, which check-sync.sh reports. Put each one on its
# default branch, when that branch holds the commit its parent records.
git submodule --quiet foreach --recursive '
  b="$(git rev-parse --abbrev-ref origin/HEAD 2>/dev/null)" && b="${b#origin/}" &&
    [ "$(git rev-parse HEAD)" = "$(git rev-parse "origin/$b")" ] && git switch -q "$b" || true'

# Print the value of top-level key $2 in JSON file $1: a string, or each string of an array, one per line.
json() {
  awk -v want="$2" '
    { text = text $0 "\n" }
    END {
      n = length(text); depth = 0; key = ""; last = ""; inside = 0
      for (i = 1; i <= n; i++) {
        c = substr(text, i, 1)
        if (c == "\"") {
          s = ""
          for (i++; i <= n; i++) {
            c = substr(text, i, 1)
            if (c == "\\") { i++; s = s substr(text, i, 1); continue }
            if (c == "\"") break
            s = s c
          }
          if (inside) print s
          else if (depth == 1 && last == ":") { if (key == want) { print s; exit } }
          else if (depth == 1) key = s
          last = "\""; continue
        }
        if (c ~ /[ \t\r\n]/) continue
        if (c == "{" || c == "[") { depth++; if (depth == 2 && last == ":" && key == want && c == "[") inside = 1 }
        else if (c == "}" || c == "]") { if (inside && depth == 2) exit; depth-- }
        last = c
      }
    }' "$1"
}

lower="vendor/$base"
[[ -f "$lower/.claude-plugin/plugin.json" ]] || fail "$url has no .claude-plugin/plugin.json, so it is not a plugin"
[[ -f "$lower/.claude-plugin/marketplace.json" ]] || fail "$url has no .claude-plugin/marketplace.json"
plugin="$(json "$lower/.claude-plugin/plugin.json" name)"
market="$(json "$lower/.claude-plugin/marketplace.json" name)"
[[ -n "$plugin" && -n "$market" ]] || fail "no name in $url's .claude-plugin/plugin.json or marketplace.json"
markets=("$market")
while IFS= read -r m; do
  [[ -n "$m" && " ${markets[*]} " != *" $m "* ]] && markets+=("$m")
done < <(json "$lower/.claude-plugin/marketplace.json" allowCrossMarketplaceDependenciesOn)

# The shallowest chrisfls-stack under the base, the one that holds install-adapter.sh.
stack="$(find "$lower" -path '*/scripts/install-adapter.sh' -type f | awk '{ print gsub("/", "/"), $0 }' | sort -n | head -n 1 | cut -d ' ' -f 2-)"
[[ -n "$stack" ]] || fail "no scripts/install-adapter.sh under $lower; is its chrisfls-stack submodule missing?"
stack="${stack%/scripts/install-adapter.sh}"
branch="$(git -C "$lower" rev-parse --abbrev-ref origin/HEAD 2>/dev/null || true)"
branch="${branch#origin/}"
branch="${branch:-master}"

description="${description:-Skills that build on $plugin.}"
description="${description//\\/\\\\}"
description="${description//\"/\\\"}"
owner="$(git config user.name || true)"
owner="${owner:-$name}"
owner="${owner//\\/\\\\}"
owner="${owner//\"/\\\"}"
allow="$(printf '"%s", ' "${markets[@]}")"
allow="${allow%, }"

mkdir -p .claude-plugin .codex-plugin .antigravity-plugin "templates/$index" ".agents/skills/commit-$name"

cat >.claude-plugin/plugin.json <<EOF
{
  "name": "$name",
  "description": "$description",
  "author": { "name": "$owner" },
  "dependencies": ["$plugin@$market"]
}
EOF

cat >.claude-plugin/marketplace.json <<EOF
{
  "name": "$name",
  "owner": { "name": "$owner" },
  "allowCrossMarketplaceDependenciesOn": [$allow],
  "plugins": [{ "name": "$name", "description": "$description", "source": "./" }]
}
EOF

cat >.codex-plugin/plugin.json <<EOF
{
  "name": "$name",
  "description": "$description",
  "version": "0.1.0",
  "skills": "./skills/"
}
EOF

cat >.antigravity-plugin/plugin.json <<EOF
{
  "\$schema": "https://antigravity.google/schemas/v1/plugin.json",
  "name": "$name",
  "description": "$description",
  "version": "0.1.0"
}
EOF

cat >hooks.json <<'EOF'
{
  "session-context": {
    "SessionStart": [
      { "type": "command", "command": "./scripts/session-context.sh antigravity", "timeout": 10 }
    ]
  }
}
EOF

cat >"templates/$index/SKILL.md" <<EOF
---
name: $index
description: Use when {{triggers}}.
user-invocable: false
disable-slash-command: true
---

# $name

This is only an index: the rules are in the files it names. Before your next step, read \`../<name>/SKILL.md\` from this skill's folder for every situation below that fits, not only the first, and follow each.

{{index}}
EOF

cat >CLAUDE.md <<'EOF'
@AGENTS.md
EOF

cat >AGENTS.md <<EOF
@$lower/AGENTS.md

# Developing $name

$name is a layer plugin that builds on $plugin, which it vendors as a Git submodule at \`$lower\`. The guidelines imported above apply here too. Paths in them are relative to the repository they come from.

Each layer is a Git repository of its own. A file under \`$lower/\` belongs to $plugin, or to a layer that $plugin vendors in turn. Every other file belongs to $name.

- Put each change in the lowest layer whose readers may all see it.
- Never mention $name, or anything only $name needs, in a layer below it.

## Repository skills

- \`commit-$name\`: changing, committing or pushing anything in this checkout, a submodule included.

Before your final reply, after changing anything in this checkout, run \`$stack/scripts/check-sync.sh --fetch .\`. It checks this repository and every submodule under it.
EOF

cat >".agents/skills/commit-$name/SKILL.md" <<EOF
---
name: commit-$name
description: Use when changing, committing or pushing a file of $name or of a submodule under its vendor/, or when moving a submodule's pointer.
---

# Commit $name

$name vendors $plugin at \`$lower\`. A change under \`$lower/\` belongs to $plugin or to a layer below it, and goes there first, because this repository only points at a commit of it.

## A change to a layer below

1. In \`$lower\`, run \`git switch $branch\` and \`git pull --ff-only\`, so that the change starts from the layer's latest commit.
2. Make, commit and push the change there, as \`$lower/AGENTS.md\` and that layer's own commit skill say. They push any layer further down first.
3. At this repository's root, run \`$stack/scripts/install-adapter.sh .\` and \`$stack/scripts/link-repository-skills.sh . $lower\`.
4. Stage what they changed, and the new pointer: \`git add $lower\`.

Never commit a pointer to a commit that the submodule's \`origin/$branch\` does not hold, because a clone of $name could not check it out.

## A change to $name

1. After changing a skill, run \`$stack/scripts/skill-index.sh .\` and \`$stack/scripts/codex-skill-policy.sh .\`.
2. Run \`claude plugin validate .\`.
3. Commit, then push. In a new clone, run \`git config push.recurseSubmodules on-demand\` once, so that each push also pushes the submodule commits it points at.
4. Run \`$stack/scripts/check-sync.sh --fetch .\`, and fix what it reports.
EOF

"$stack/scripts/install-adapter.sh" . >/dev/null
"$stack/scripts/link-repository-skills.sh" . "$lower" >/dev/null
git config push.recurseSubmodules on-demand
git add -A

echo "create-layer-plugin: created $name on $plugin in $(pwd). Review the staged files, then commit and push them."
