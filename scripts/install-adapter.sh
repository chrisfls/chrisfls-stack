#!/usr/bin/env bash
# Copy this plugin's harness adapter into a layer plugin, so the layer plugin loads its own skills,
# hidden ones included, the same way. Rerun it after the adapter changes here.
#
# Usage: install-adapter.sh [--check] <layer plugin root>
#   --check  change nothing; exit 1 when a copy is missing or differs from this plugin's file
#
# The adapter files are generic: they read the plugin name from the layer plugin's own
# .claude-plugin/plugin.json and plugin folder. Reads no environment variables.
set -euo pipefail

files=(index.ts amp/index.ts hooks/hooks.json scripts/skills.sh scripts/session-context.sh scripts/skill-config.sh scripts/read-refused-skill.sh)

check=0
[[ "${1:-}" == --check ]] && { check=1; shift; }
if [[ $# -ne 1 ]]; then
  echo "usage: install-adapter.sh [--check] <layer plugin root>" >&2
  exit 2
fi
source_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target="$(cd "$1" && pwd)"
if [[ "$target" == "$source_root" ]]; then
  echo "install-adapter: the target is this plugin itself" >&2
  exit 2
fi

stale=0
for file in "${files[@]}"; do
  if cmp -s "$source_root/$file" "$target/$file"; then continue; fi
  if ((check)); then
    echo "$file: missing or differs from the adapter in $source_root"
    stale=1
  else
    mkdir -p "$target/$(dirname "$file")"
    cp -p "$source_root/$file" "$target/$file"
    echo "$file: installed"
  fi
done
((stale)) && echo "Run install-adapter.sh $target to update it." && exit 1
exit 0
