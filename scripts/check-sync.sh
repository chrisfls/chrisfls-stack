#!/usr/bin/env bash
# Check that a repository and all of its submodules are committed, pushed and up to date,
# that their skill indexes are current (see skill-index.sh), that their skills live where their owners
# put them (see check-placement.sh), that their overrides are declared (see check-overrides.sh), that
# their skills are within the size limit (see check-skill-size.sh), that their skills' frontmatter
# parses in Amp (see check-frontmatter.sh), that a README's skill catalog lists exactly their
# skills (see check-readme.sh), that Codex hides their hidden skills (see codex-skill-policy.sh), that a
# README's context cost was measured on what they load now (see check-context-cost.sh), that the pages of
# docs/ follow the paths they cover (see check-docs.sh), that their unpushed commit subjects, and with
# --fetch the title of the current branch's open pull request, are plain sentences (see
# check-subjects.sh), that the GitHub wiki holds the docs/ of the default branch (see publish-wiki.sh,
# run with --check, and only with --fetch because it needs the network), and that each skill changed in their unpushed commits has its test recorded (see
# skill-test.sh check).
#
# Usage: check-sync.sh [--fetch] [path]
#   --fetch  fetch each repository's upstream first, to catch upstream commits not pulled yet
#   path     repository to check; defaults to the current directory
#
# Prints one line per problem and exits 1 when there is any, 0 when everything is in sync.
# An unrecorded submodule commit shows up as an uncommitted change in its parent. A submodule on a
# detached HEAD passes when origin holds that commit.
# Reads no environment variables.
set -uo pipefail

fetch=0
root=.
for arg in "$@"; do
  case "$arg" in
    --fetch) fetch=1 ;;
    -*) echo "check-sync: unknown option $arg" >&2; exit 2 ;;
    *) root="$arg" ;;
  esac
done
root="$(git -C "$root" rev-parse --show-toplevel)" || exit 2
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

problems=0
report() {
  echo "$1: $2"
  problems=$((problems + 1))
}

check() {
  local path="$1" dir="$root/$1" branch upstream counts ahead behind changes index placement overrides size frontmatter readme codex cost docs wiki rc skilltests subjects
  [[ "$path" == . ]] && dir="$root"

  if ! index="$("$here/skill-index.sh" --check "$dir" 2>&1)"; then
    report "$path" "$index"
  fi

  if [[ -f "$dir/.claude-plugin/plugin.json" ]] && ! placement="$("$here/check-placement.sh" "$dir" 2>&1)"; then
    report "$path" "$placement"
  fi

  if [[ -f "$dir/.claude-plugin/plugin.json" ]] && ! overrides="$("$here/check-overrides.sh" "$dir" "$root" 2>&1)"; then
    report "$path" "$overrides"
  fi

  if [[ -f "$dir/.claude-plugin/plugin.json" ]] && ! size="$("$here/check-skill-size.sh" "$dir" 2>&1)"; then
    report "$path" "$size"
  fi

  if [[ -f "$dir/.claude-plugin/plugin.json" ]] && ! frontmatter="$("$here/check-frontmatter.sh" "$dir" 2>&1)"; then
    report "$path" "$frontmatter"
  fi

  if [[ -f "$dir/.claude-plugin/plugin.json" ]] && ! readme="$("$here/check-readme.sh" "$dir" 2>&1)"; then
    report "$path" "$readme"
  fi

  if ! codex="$("$here/codex-skill-policy.sh" --check "$dir" 2>&1)"; then
    report "$path" "$codex"
  fi

  if [[ -f "$dir/.claude-plugin/plugin.json" ]] && ! cost="$("$here/check-context-cost.sh" "$dir" 2>&1)"; then
    report "$path" "$cost"
  fi

  if [[ -d "$dir/docs" ]] && ! docs="$("$here/check-docs.sh" "$dir" 2>&1)"; then
    report "$path" "$docs"
  fi

  if ((fetch)) && [[ -d "$dir/docs" ]]; then
    wiki="$("$here/publish-wiki.sh" --check "$dir" 2>&1)"
    rc=$?
    if ((rc == 1)); then
      report "$path" "$wiki"
    elif ((rc)); then
      echo "$path: warning: $wiki; the wiki was not checked"
    fi
  fi

  if ((fetch)); then
    subjects="$("$here/check-subjects.sh" --pr "$dir" 2>&1)" || report "$path" "$subjects"
  else
    subjects="$("$here/check-subjects.sh" "$dir" 2>&1)" || report "$path" "$subjects"
  fi

  changes="$(git -C "$dir" status --porcelain --ignore-submodules=none)"
  if [[ -n "$changes" ]]; then
    report "$path" "uncommitted changes:"$'\n'"$(sed 's/^/    /' <<<"$changes")"
  fi

  if ! branch="$(git -C "$dir" symbolic-ref -q --short HEAD)"; then
    # A submodule detached on a commit that origin holds, such as a base's own submodule that its
    # parent pins behind the default branch, holds nothing to lose. A commit made there is not held.
    if [[ "$path" != . ]]; then
      if ((fetch)) && ! timeout 20 git -C "$dir" fetch -q origin 2>/dev/null; then
        echo "$path: warning: could not fetch origin; checked against the last fetch"
      fi
      [[ -n "$(git -C "$dir" for-each-ref --count=1 --contains HEAD refs/remotes/origin)" ]] && return
    fi
    report "$path" "detached HEAD; switch to the default branch before committing"
    return
  fi
  if ! upstream="$(git -C "$dir" rev-parse -q --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null)"; then
    report "$path" "branch $branch has no upstream; push it with --set-upstream"
    return
  fi
  if ((fetch)) && ! timeout 20 git -C "$dir" fetch -q "${upstream%%/*}" 2>/dev/null; then
    echo "$path: warning: could not fetch ${upstream%%/*}; checked against the last fetch"
  fi
  if [[ -d "$dir/skills" ]] && ! skilltests="$("$here/skill-test.sh" check '@{u}..HEAD' --root "$dir" 2>&1)"; then
    report "$path" "$skilltests"
  fi

  counts="$(git -C "$dir" rev-list --left-right --count "HEAD...@{u}")"
  read -r ahead behind <<<"$counts"
  ((ahead)) && report "$path" "$ahead commit(s) on $branch not pushed to $upstream"
  ((behind)) && report "$path" "$behind commit(s) on $upstream not pulled into $branch; pull, then record the new pointer in the parent"
}

check .
while IFS= read -r sub; do
  [[ -n "$sub" ]] && check "$sub"
done < <(git -C "$root" submodule foreach --quiet --recursive 'echo "$displaypath"')

if ((problems)); then
  echo "Fix only what your own changes caused: commit and push them from the innermost submodule outward, and record each new submodule commit in its parent. Leave changes that another session made, and name them in your reply."
  exit 1
fi
