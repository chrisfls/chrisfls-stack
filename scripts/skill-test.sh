#!/usr/bin/env bash
# Run, check and tabulate the skill tests of one layer: this plugin, or a plugin that vendors it, each
# with its own evals/ and evals.jsonl. The skill-tests repository skill says when to run what.
#
# Usage:
#   skill-test.sh run    [SKILL...] [--root DIR] [--model M] [--effort E] [--runs 3] [--kind trigger|skip|behavior]
#                        [--jobs 4] [--max-cost USD] [--keep-temp]
#   skill-test.sh run    evals/<skill>/<timestamp>.md [--root DIR] [--jobs 4] [--keep-temp]
#   skill-test.sh check  [RANGE] [--root DIR]
#   skill-test.sh matrix [--root DIR]... [--at DATE|TIME] [--skill NAME]
#   skill-test.sh comment PR [--root DIR] [--print] [--from-base]
#
# Test files:
#   evals/<skill>.md, the persistent test of a skill. "## trigger" or "## trigger: <slug>" is a request the
#     skill should load for, "## skip" or "## skip: <slug>" a nearby request it should not load for, and
#     "## behavior: <slug>" a request followed by "### Passes when" and its graders. An optional frontmatter
#     at the top sets max_turns, tools and disallowed_tools for the behavior cases, and fixture for every
#     case. A trigger or skip prompt without frontmatter of its own runs with at most 6 turns and only
#     Read, Glob, Grep and Skill.
#   evals/<skill>/<YYYYMMDDTHHMMZ>.md, the test of one change, named by the UTC time it was written, with
#     seconds, YYYYMMDDTHHMMSSZ, when two tests of a skill fall in one minute. Its frontmatter has kind
#     (feature or fix), change, the OpenSpec change or none, and optionally expect: skip, for a change after
#     which the skill must not load for the prompt, effort (low, medium, high, xhigh or max; low when
#     absent), for a test whose reader would run at that effort, max_turns, tools, disallowed_tools and
#     fixture. Then a "# title",
#     the prompt, and "## Passes when" with its graders.
#   A behavior case or a change test runs with at most 10 turns, the tools Read, Glob, Grep and Skill, and
#   never Bash, unless its frontmatter says otherwise. WebSearch and WebFetch in its tools reach the real web,
#   so its result can change with what the web holds. Each grader is one "- " line:
#     says: /regex/flags   the last message matches     trace: /regex/flags   the session trace matches
#     reads: regex         a Read of a matching path, or a Bash command, such as cat, that names one
#     uses: Tool [regex]   a call of Tool, with matching input
#     judge: question      a model answers yes; at most one per case
#     not says: or not trace: passes when the regex does not match
#   Every case also gets a generated "loaded" grader, a regex over the trace that sees a Skill call for the
#   skill, a Read or a Bash command, such as cat, of its SKILL.md, or the top of its frontmatter in a command's
#   output. In a behavior case a Read of one of its references/ counts too, since another skill can send the
#   agent straight to one. It must match, except in a skip case or a change test with expect: skip, where it
#   must not, and a case that expects a load and whose prompt starts with the skill's own command,
#   /<plugin>:<skill>, gets none. Nor does a behavior case with an "Instructions:" line, because the user's
#   instructions can hold the rule themselves, so only what the agent does counts there. A run passes when every
#   grader passes; a run its max_turns stopped counts as finished, and any other error fails it.
#   Every case starts in the fixture repository: evals/fixtures/repo.sh of this plugin, next to this script,
#   builds a made-up app with a Git history in the run's folder, as its header says. A test whose frontmatter
#   says fixture: none, such as one about this plugin itself, starts in an empty folder instead. One that says
#   fixture: <name> starts in the fixture repository, then runs evals/fixtures/<name>.sh of the layer in the
#   run's folder with the run's HOME, such as to write a user's file under $HOME/.config. The export lines it
#   writes to $HOME/.session-env reach the agent's Bash tool, as those of a plugin's SessionStart hook do. It
#   may also write names of evals/fixtures/layers/ to $HOME/.session-layers, one per line. Each is a made-up
#   layer plugin, whose session hook then runs at the start of the session.
#   A prompt whose first line is "Instructions: <answers>" loses that line. The run's user then has the text that
#   setup-instructions.sh writes for those answers, such as recommended, in its instructions. A run loads no
#   CLAUDE.md, so a SessionStart hook of the copy gives the agent the text, as the user's ~/.claude/CLAUDE.md.
#   A test-only skill lives in evals/fixtures/skills/<name>/ of the layer, such as one that shows a whole
#   convention of which shipped skills use only parts, and its tests in evals/<name>/ as any skill's. The
#   plugin never loads it: its tests run in a copy that also holds every skill of evals/fixtures/skills/ in
#   skills/, and no other test sees them. check needs no trigger, skip or change test of a test-only skill.
#   The fixture's bin/ goes first on the PATH of the agent's Bash tool in every run, through a SessionStart
#   hook that the script adds to the test copy of the plugin, since the PATH of this process never reaches
#   the sandbox. So a test may allow Bash and still find a made-up world: bin/gh answers from
#   gh/merged-prs.json and gh/open-prs.json, opens a draft for gh pr create --draft, edits the title or body of an
#   open pull request, and refuses every other write. python3, python and pytest have the packages that the
#   made-up app asks for, which each run of this script installs with pip in a few seconds. On a Mac where the
#   first git is /usr/bin/git, the Xcode shim, which fails in the sandbox, the script adds a bin/git that runs
#   the next git on PATH, with its git-upload-pack and git-receive-pack, and warns when there is none.
#
# run with skill names, or none for every evals/<skill>.md, runs persistent cases, by default on haiku at low
#   effort, 3 times each, and passes a case at 2 of 3 runs. A case under that runs 9 more times, and 12 times in
#   the layer as it is at the merge base with the default branch of origin, with the test as it is now. It then
#   passes at 8 of 12, and fails only when it also does worse than the base: a one-sided Fisher exact test under
#   0.05, such as 7 of 12 against 12, or 3 against 8. Otherwise it is "same". 3 runs alone cannot tell: a case
#   that passes 8 of 10 runs falls under 2 of 3 in one of ten tries. There is no base run for a case the merge
#   base does not have, or when nothing but tests changed since; then a case under 8 of 12 fails. With --runs,
#   it runs that many times and passes at 2/3 of them. It prints each case beside the previous result on the
#   same model and effort, and exits 1 when a case fails.
# run with a change test runs it 6 times on haiku at the effort its frontmatter sets, low when it sets none,
#   on the working tree, and passes it at 4. For
#   kind fix it also runs it against the skill as it is at the merge base with the default branch of origin,
#   which the head must beat. It refuses a test that has landed: one the default branch of origin holds.
# Both append one line per case to evals.jsonl at the layer root, then sort its lines by skill, then by date,
#   keeping each line's bytes, so that branches that test different skills change different parts of it and
#   merge without a conflict, on GitHub too. Local merges also take the union of both sides (see
#   .gitattributes). A change test's case is its timestamp. A line's "date" is the UTC time of the run, such
#   as 2026-12-13T04:22:31Z; older lines hold only the day, and every reader takes both. A line's hash covers
#   the skill's folder, except the agents/openai.yaml that codex-skill-policy.sh writes, and the test file,
#   by Git blob id, so the same files give the same hash from the working tree or from a commit. Where
#   several lines match, the latest by date wins.
# check starts no model. For every test file at the end of RANGE, outside evals/fixtures/, it checks names, headings, graders, that
#   no prompt names its skill outside a leading /<plugin>:<skill>, and that a change: other than none names a
#   folder of openspec/changes/, active or archived. For each skill whose folder changed in RANGE, unless every commit that changed it carries
#   "Skill-test: skip (<reason>)", it needs a trigger and a skip case, except for a skill only the user can
#   invoke that no index lists, and a change test that has not landed, names a change and has a passing
#   result line with the current hash, with a beaten base for a fix. Each fix test that RANGE adds needs a
#   copy in evals/<skill>.md in RANGE too: a ## behavior: or ## trigger case with the same prompt, whitespace
#   aside, or a ## skip case for one with expect: skip. It also flags evals/log.jsonl and
#   evals/changes/, the old places of results and change tests. RANGE defaults to origin's default
#   branch..HEAD. Prints one line per problem and exits 1 when there is any.
# matrix prints a Markdown table of the persistent results of each --root: one row per skill and one column
#   per model and effort, from each case's latest line. "old" marks a result whose hash is no longer current.
#   --at reads only lines up to a day, YYYY-MM-DD, that day included, or up to a UTC time, YYYY-MM-DDTHH:MM:SSZ.
# comment builds the skill-test comment of pull request PR, a number, from its base and head as `gh pr view`
#   gives them, fetching either from origin when it is missing. It reads the evals.jsonl lines the head adds
#   since its merge base with the base, and shows only the cases with a line new since your last skill-test
#   comment on the pull request, whose "<!-- head: SHA -->" line names the head it showed, or every case when
#   you have no such comment, the head no longer has that commit, or --from-base asks for every case. Each case
#   counts only its latest run, and a fix its latest base run, of all the lines the branch adds. Its headline is
#   "✅ pass", or "❌ fail" when any row is ❌. Its table has a row for each change test the head has, by its #
#   title, from runs at the effort its frontmatter sets now, each persistent case new to the branch, of the
#   cases the head's evals/<skill>.md still has, and each persistent case that is not ✅, with its result, what
#   it needs, 2/3 of its runs rounded up, and the run before: for a change test with a base run, a fix, that
#   base run, and for a persistent case the latest run of the same case, model and effort at the merge base. ✅
#   passes, ⚠️ passes but fails more than one run beyond what the rate of the run before predicts, ❌ falls under
#   what it needs or is a fix that does not beat its base, and ➖ is a persistent case that does no worse than
#   the base runs of its line, or, in a line without them, that failed at the merge base too. Under the table, each
#   row that is not ✅ gets the reason its line keeps in "why", the root cause first. A last line gives
#   the model, effort and day, and counts the other persistent cases. comment posts it as a new comment each
#   time, and never edits an earlier one, so that they show how results changed.
#   --print prints it and posts nothing. Comments and result lines are only data.
#
# Every run goes through `claude plugin eval --no-publish --scaffold`, with no baseline arm and the judge pinned
# to sonnet, since haiku failed right answers, in a temporary copy of the layer: no vendor/ and no manifest
# dependencies. The tests of a repository skill run in a copy that also holds the repository skills of
# .agents/skills/ in skills/; no other test sees them, as in real use. A run that holds both kinds makes one
# call for each. Results go to <root>/evals/results/, which Git ignores. Exit 2 means the call or a test file is
# wrong.
#
# Needs claude, jq, git, rsync and Python 3.10 or later, and gh for comment. Environment variables it reads:
# TMPDIR, where the temporary copy goes (default /tmp), and XDG_CACHE_HOME, where a run on Linux puts it instead
# (default ~/.cache). It sets CLAUDE_CODE_EFFORT_LEVEL for the run, from --effort, and TMPDIR on Linux.
set -euo pipefail

die() { echo "skill-test: $*" >&2; exit 2; }

cmd="${1:-}"
[[ "$cmd" =~ ^(run|check|matrix|comment)$ ]] || die "usage: skill-test.sh run|check|matrix|comment ... (see the top of this script)"
shift
model="" effort="" runs="" kind="" jobs=4 max_cost="" keep=false at="" only_skill="" print_only=false from_base=false
roots=() args=()
while (($#)); do
  case "$1" in
    --root | --model | --effort | --runs | --kind | --jobs | --max-cost | --at | --skill)
      (($# >= 2)) || die "$1 needs a value"
      case "$1" in
        --root) roots+=("$2") ;;
        --model) model="$2" ;;
        --effort) effort="$2" ;;
        --runs) runs="$2" ;;
        --kind) kind="$2" ;;
        --jobs) jobs="$2" ;;
        --max-cost) max_cost="$2" ;;
        --at) at="$2" ;;
        --skill) only_skill="$2" ;;
      esac
      shift 2 ;;
    --keep-temp) keep=true; shift ;;
    --print) print_only=true; shift ;;
    --from-base) from_base=true; shift ;;
    -*) die "unknown option $1" ;;
    *) args+=("$1"); shift ;;
  esac
done
nargs=${#args[@]} nroots=${#roots[@]}
[[ "$print_only" == false || "$cmd" == comment ]] || die "--print goes with comment only"
[[ "$from_base" == false || "$cmd" == comment ]] || die "--from-base goes with comment only"

slug_re='^[a-z0-9]+(-[a-z0-9]+)*$'
# worse(p; n; bp; bn), for jq: true when p passes of n runs are fewer than bp of bn by more than chance, a
# one-sided Fisher exact test under 0.05.
worse='def lc($n; $k): ($n + 1 | lgamma) - ($k + 1 | lgamma) - ($n - $k + 1 | lgamma);
    def worse($p; $n; $bp; $bn): ($p + $bp) as $t
      | [range([0, $t - $bn] | max; $p + 1) | lc($n; .) + lc($bn; $t - .) - lc($n + $bn; $t) | exp] | add < 0.05;'
results=evals.jsonl # the results history of a layer, at its root
change_re='^[0-9]{8}T[0-9]{4}([0-9]{2})?Z\.md$' # evals/<skill>/<this>, from date -u +%Y%m%dT%H%MZ

# ---- Skills and hashes. Paths are relative to the layer root. A source is "-" for the working tree, or a commit.

# Every skill folder of a source, one per line: a folder under skills/ or .agents/skills/ with a SKILL.md.
skill_dirs() { # root source
  local f
  if [[ "$2" == - ]]; then
    (cd "$1" && git ls-files -co --exclude-standard -- skills .agents/skills 2>/dev/null) | grep -E '(^|/)SKILL\.md$' |
      while IFS= read -r f; do [[ ! -f "$1/$f" ]] || dirname "$f"; done
  else
    git -C "$1" ls-tree -r --name-only "$2" -- skills .agents/skills 2>/dev/null | grep -E '(^|/)SKILL\.md$' |
      while IFS= read -r f; do dirname "$f"; done
  fi
  return 0
}

skill_dir() { # root source name -> the folder of the skill, or of the test-only skill of that name
  local d
  d="$(skill_dirs "$1" "$2" | awk -v n="$3" '{ k = split($0, p, "/") } p[k] == n { print; exit }')"
  if [[ -z "$d" ]]; then
    if [[ "$2" == - ]]; then
      [[ ! -f "$1/evals/fixtures/skills/$3/SKILL.md" ]] || d="evals/fixtures/skills/$3"
    elif git -C "$1" cat-file -e "$2:evals/fixtures/skills/$3/SKILL.md" 2>/dev/null; then
      d="evals/fixtures/skills/$3"
    fi
  fi
  [[ -z "$d" ]] || printf '%s\n' "$d"
}

# "path blob" for each file of a skill folder, leaving out any skill inside it, then for each extra file.
skill_blobs() { # root source dir [file...]
  local root="$1" src="$2" dir="$3" f
  shift 3
  {
    if [[ "$src" == - ]]; then
      (cd "$root" && git ls-files -co --exclude-standard -- "$dir/") | while IFS= read -r f; do
        [[ ! -f "$root/$f" ]] || printf '%s %s\n' "$f" "$(git -C "$root" hash-object -- "$f")"
      done
    else
      git -C "$root" ls-tree -r "$src" -- "$dir/" | awk -F'\t' '{ split($1, a, " "); print $2 " " a[3] }'
    fi
  } | awk -v d="$dir" '
    { line[NR] = $0; split($0, a, " "); path[NR] = a[1]
      if (path[NR] ~ /\/SKILL\.md$/) { s = path[NR]; sub(/\/SKILL\.md$/, "", s); own[s] = 1 } }
    END { for (i = 1; i <= NR; i++) { p = path[i]; keep = (p != d "/agents/openai.yaml")
            while (p ~ /\//) { sub(/\/[^\/]*$/, "", p); if (p == d) break; if (p in own) { keep = 0; break } }
            if (keep) print line[i] } }'
  for f in "$@"; do
    if [[ "$src" == - ]]; then
      [[ ! -f "$root/$f" ]] || printf '%s %s\n' "$f" "$(git -C "$root" hash-object -- "$f")"
    else
      git -C "$root" ls-tree "$src" -- "$f" | awk -F'\t' '{ split($1, a, " "); print $2 " " a[3] }'
    fi
  done
  return 0
}

hash_lines() { LC_ALL=C sort | git hash-object --stdin | cut -c1-12; }
hash_of() { skill_blobs "$@" | hash_lines; } # root source dir [file...] -> 12 hex digits

# Succeeds for a skill that no model can load on its own and that no index lists: it needs no trigger case.
no_trigger_skill() { # index.tsv or "", name; the SKILL.md on stdin
  awk '
    /^---[[:space:]]*$/ { if (++fence == 2) exit; next }
    fence == 1 && /^disable-model-invocation:[[:space:]]*true[[:space:]]*$/ { hidden = 1 }
    fence == 1 && /^metadata:[[:space:]]*$/ { meta = 1; next }
    fence == 1 && meta && /^[^[:space:]]/ { meta = 0 }
    fence == 1 && meta && $1 == "index:" { indexed = 1 }
    END { exit !(hidden && !indexed) }' || return 1
  [[ -z "$1" ]] || ! awk -F '\t' -v n="$2" '$1 !~ /^#/ && $1 == n { found = 1 } END { exit !found }' "$1"
}

# A prompt names its skill when it holds the name, or, for a one-word name, a skill-shaped mention of it.
# A prompt that starts with the skill's own command, /<plugin>:<skill>, may: the check skips that command.
prompt_names_skill() { # file name
  local text spaced
  text="$(awk -v s="$2" 'NR == 1 && /^---[[:space:]]*$/ { fm = 1; print; next }
    fm && /^---[[:space:]]*$/ { fm = 0; print; next }
    !fm && !seen && NF { seen = 1; if ($1 ~ /^\// && substr($1, length($1) - length(s)) == ":" s) sub(/^[[:space:]]*[^[:space:]]+/, "") }
    { print }' "$1" | tr '[:upper:]' '[:lower:]')"
  spaced="${2//-/ }"
  if [[ "$2" == *-* ]]; then
    [[ "$text" == *"$2"* || "$text" == *"$spaced"* ]]
  else
    grep -Eq "(skill:|/|\`)$2\b|\b$2 skill|skill $2\b" <<<"$text"
  fi
}

# ---- Test files.

# split_test FILE OUT MODE: writes each case of a test file to OUT/<case>/prompt.md and OUT/<case>/graders/<name>.md,
# in the native format of `claude plugin eval`, and prints "case<TAB>kind" for each. MODE is persistent or change.
# Prints "error<TAB>message" for a problem.
split_test() {
  awk -v out="$2" -v mode="$3" -v id="$(basename "$1" .md)" -v slugre="$slug_re" '
    BEGIN { q = sprintf("%c", 39); turns = 10; tools = "[Read, Glob, Grep, Skill]"; notools = "[Bash]" }
    function err(m) { print "error\t" m }
    function trim(t) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", t); return t }
    function flush(   i, a, b, d) {
      if (target == "") { n = 0; return }
      a = 1; while (a <= n && buf[a] ~ /^[[:space:]]*$/) a++
      b = n; while (b >= a && buf[b] ~ /^[[:space:]]*$/) b--
      if (a > b) err(label " is empty")
      d = target; sub(/\/[^\/]*$/, "", d); system("mkdir -p \"" d "\"")
      printf "" > target
      if (curkind == "behavior" || curkind == "change")
        printf "---\nmax_turns: %s\nallowed_tools: %s\ndisallowed_tools: %s\n---\n", turns, tools, notools > target
      for (i = a; i <= b; i++) print buf[i] > target
      close(target); n = 0; target = ""
    }
    function opencase(c, k) {
      if (c in seen) err("case " c " appears twice")
      seen[c] = 1; cur = c; curkind = k; kinds[c] = k; graders[c] = 0; grading = 0
      print c "\t" k
      target = out "/" cur "/prompt.md"; label = "the prompt of " c
    }
    # One "- <kind>: <argument>" line of a Passes when list, as a native grader file named <kind>-<n>.
    function grader(t,   k, arg, re, flags, tool, f, neg) {
      neg = sub(/^not[[:space:]]+/, "", t)
      k = t; sub(/:.*/, "", k); arg = trim(substr(t, length(k) + 2))
      if (t !~ /^[a-z]+:/ || k !~ /^(says|trace|reads|uses|judge)$/) { err("\"- " t "\" under Passes when is not says:, trace:, reads:, uses: or judge:"); return }
      if (neg && k !~ /^(says|trace)$/) { err("\"- not " t "\": only says: and trace: take not"); return }
      if (arg == "") { err("\"- " t "\" needs an argument"); return }
      graders[cur]++
      f = out "/" cur "/graders/" k "-" (++count[cur SUBSEP k]) ".md"
      system("mkdir -p \"" out "/" cur "/graders\"")
      if (k == "says" || k == "trace") {
        if (arg !~ /^\/.+\/[a-z]*$/) { err(k ": takes a /regex/ with optional flags, such as /typecheck/i, in " cur); return }
        flags = arg; sub(/.*\//, "", flags); re = substr(arg, 2, length(arg) - length(flags) - 2)
        printf "---\ntype: regex\nmatch: %s\ntarget: %s\n%s---\n%s\n", (neg ? "not_contains" : "contains"), (k == "says" ? "last_message" : "trace"),
          (flags == "" ? "" : "flags: " flags "\n"), re > f
      } else if (k == "reads") {
        # A Read that succeeded shows "filePath" in the trace, and a Bash command, such as cat, "command".
        printf "---\ntype: regex\nmatch: contains\ntarget: trace\n---\n\"filePath\":\"[^\"]*(?:%s)|\"command\":\"(?:[^\"\\\\]|\\\\.)*(?:%s)\n", arg, arg > f
      } else if (k == "uses") {
        tool = arg; sub(/[[:space:]].*/, "", tool); re = trim(substr(arg, length(tool) + 1))
        if (tool !~ /^[A-Za-z_][A-Za-z0-9_]*$/) { err("uses: takes a tool name and an optional regex, such as uses: Skill, in " cur); return }
        gsub(q, q q, re)
        printf "---\ntype: tool_used\ntool: %s\n%smin: 1\n---\n", tool, (re == "" ? "" : "input_match: " q re q "\n") > f
      } else {
        printf "---\ntype: llm\n---\n%s\n\nPASS when the answer is yes. FAIL when it is no.\n", arg > f
      }
      close(f)
    }
    function heading(level,   h) { h = $0; sub("^" level "[[:space:]]+", "", h); return trim(h) }
    # The frontmatter: run settings, and in a change test kind, change and expect, which check and run read.
    NR == 1 && /^---[[:space:]]*$/ { front = 1; next }
    front && /^---[[:space:]]*$/ { front = 0; next }
    front {
      k = $0; sub(/:.*/, "", k); k = trim(k); v = $0; sub(/^[^:]*:/, "", v); v = trim(v)
      if (k == "max_turns") { if (v ~ /^[1-9][0-9]*$/) turns = v; else err("max_turns: takes a number") }
      else if (k == "tools" || k == "disallowed_tools") {
        if (v !~ /^\[.*\]$/) err(k ": takes a list, such as [Read, Grep]"); else if (k == "tools") tools = v; else notools = v
      }
      else if (k == "fixture") { if (v != "none" && v !~ /^[a-z0-9]+(-[a-z0-9]+)*$/) err("fixture: takes none, for a test that starts in an empty folder, or the name of a setup script in evals/fixtures/") }
      else if (mode == "change" && k ~ /^(kind|change|expect)$/) { }
      else if (mode == "change" && k == "effort") { if (v !~ /^(low|medium|high|xhigh|max)$/) err("effort: takes low, medium, high, xhigh or max") }
      else if (mode == "change" && k == "skill") err("drop skill: from the frontmatter; the folder evals/<skill>/ names the skill")
      else if (k != "") err("the frontmatter has no key " k ":" (mode == "change" ? "; it takes kind, change, expect, effort, max_turns, tools, disallowed_tools and fixture" : "; it takes max_turns, tools and disallowed_tools, for the behavior cases, and fixture"))
      next
    }
    # A change test: a # title, the prompt, then ## Passes when.
    mode == "change" && !titled {
      if (/^[[:space:]]*$/) next
      titled = 1; opencase(id, "change")
      if (/^#[[:space:]]/) next
      err("a change test starts with a # title, after its frontmatter")
    }
    /^(```|~~~)/ && !grading { fence = !fence }
    !fence && mode == "change" && /^##[[:space:]]/ {
      h = heading("##")
      if (tolower(h) == "passes when") { flush(); if (grading) err("a change test has one ## Passes when"); grading = 1; next }
      if (h ~ /^(prompt|grader)(:|$)/) { flush(); err("\"## " h "\" is the old format: write a # title, the prompt and ## Passes when, as the skill-tests skill says"); next }
      if (h ~ /^(trigger|skip|behavior)(:|$)/) { flush(); err("\"## " h "\" belongs in a persistent test, evals/<skill>.md"); next }
    }
    !fence && mode == "persistent" && /^##[[:space:]]/ {
      h = heading("##")
      if (h ~ /^(trigger|skip)(:|$)/) {
        flush(); k = h; sub(/:.*/, "", k); sl = h; sub(/^[a-z]+:?[[:space:]]*/, "", sl)
        if (h ~ /:/ && sl !~ slugre) err("heading \"## " h "\" needs a slug of lowercase words joined by hyphens")
        opencase(sl == "" ? k : k "-" sl, k); next
      }
      if (h ~ /^behavior(:|$)/) {
        flush(); sl = h; sub(/^behavior:?[[:space:]]*/, "", sl)
        if (sl !~ slugre) err("heading \"## " h "\" needs a slug: ## behavior: <slug>")
        opencase("behavior-" sl, "behavior"); next
      }
      if (tolower(h) == "passes when" || h ~ /^(grader|prompt)(:|$)/) {
        flush(); cur = ""; curkind = ""; grading = 0
        err("\"## " h "\" does not go in a persistent test; a behavior case ends with ### Passes when"); next
      }
    }
    !fence && mode == "persistent" && /^###[[:space:]]/ {
      h = heading("###")
      if (tolower(h) == "passes when") {
        flush()
        if (curkind != "behavior") { err("\"### Passes when\" is not under a ## behavior: case"); next }
        if (grading) err(cur " has two ### Passes when")
        grading = 1; next
      }
      if (h ~ /^grader(:|$)/) { flush(); err("\"### " h "\" is the old format: list graders as - bullets under ### Passes when"); next }
    }
    grading {
      if (/^[[:space:]]*$/) next
      if (/^-[[:space:]]/) { t = $0; sub(/^-[[:space:]]+/, "", t); grader(trim(t)) }
      else err("under Passes when each line is a - <grader> bullet, not \"" $0 "\"")
      next
    }
    target != "" { buf[++n] = $0 }
    END {
      flush()
      if (mode == "change" && !titled) err("a change test needs a # title and a prompt")
      for (c in kinds) if (kinds[c] == "behavior" && graders[c] == 0) err(c " has no ### Passes when bullets; a case without one is a ## trigger")
    }' "$1"
}

# prompt_text PROMPT: the text of a prompt.md that split_test wrote, without the run settings it puts on top
# of a behavior case or a change test, and with each run of whitespace as one space, so that a copied
# prompt compares equal to its source whatever its turns, tools or line breaks.
prompt_text() {
  awk 'NR == 1 && /^---$/ { fm = 1; next } fm && /^---$/ { fm = 0; next } !fm' "$1" | tr -s '[:space:]' ' ' | sed 's/^ //; s/ $//'
}

# latest LOG FILTER [JQ-OPTION...]: prints the result line of LOG that FILTER selects with the latest date, or
# nothing. A date is a day, from older lines, or a UTC time, and a day sorts before every time of that day.
latest() {
  local log="$1" filter="$2"
  shift 2
  [[ -f "$log" ]] || return 0
  jq -nRc "$@" "[inputs | fromjson? | select(type == \"object\") | select($filter)] | sort_by(.date) | last // empty" "$log"
}

frontmatter() { # file key -> the value of a top-level key of the file's frontmatter
  awk -v k="$2" '
    NR == 1 && !/^---[[:space:]]*$/ { exit }
    NR > 1 && /^---[[:space:]]*$/ { exit }
    NR > 1 && index($0, k ":") == 1 { v = substr($0, length(k) + 2); gsub(/^[[:space:]]+|[[:space:]]+$/, "", v); gsub(/^["\047]|["\047]$/, "", v); print v; exit }' "$1"
}

# lint_cases OUT SKILL: prints a line for each problem of the split cases listed on stdin as "case<TAB>kind".
lint_cases() {
  local out="$1" skill="$2" c k llm
  while IFS=$'\t' read -r c k; do
    [[ -f "$out/$c/prompt.md" ]] || continue
    if prompt_names_skill "$out/$c/prompt.md" "$skill"; then echo "the prompt of $c names the skill $skill; write a typical request"; fi
    llm=0
    [[ ! -d "$out/$c/graders" ]] || llm="$({ grep -lx 'type: llm' "$out/$c"/graders/*.md || true; } | wc -l | tr -d ' ')"
    if ((llm > 1)); then echo "$c has $llm judge: graders; a test has at most one"; fi
  done
  return 0
}

# ---- Layers.

layer_root() { # dir -> its absolute path, which must hold .claude-plugin/plugin.json
  local r
  r="$(cd "$1" 2>/dev/null && pwd -P)" || die "no such folder: $1"
  [[ -f "$r/.claude-plugin/plugin.json" ]] || die "$r is not a plugin root"
  printf '%s\n' "$r"
}

default_branch() { # root -> origin/<default branch>, or nothing
  local b
  if b="$(git -C "$1" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null)"; then printf '%s\n' "$b"; return; fi
  for b in origin/master origin/main; do
    if git -C "$1" rev-parse -q --verify "$b^{commit}" >/dev/null 2>&1; then printf '%s\n' "$b"; return; fi
  done
}

landed() { # root file -> succeeds when the default branch of origin holds the file
  local b
  b="$(default_branch "$1")"
  [[ -n "$b" ]] && git -C "$1" cat-file -e "$b:$2" 2>/dev/null
}

# Succeeds when NAME is none, or an OpenSpec change of SOURCE, active or archived as <date>-NAME.
change_exists() { # root source name
  [[ "$3" == none ]] && return 0
  [[ "$3" =~ $slug_re ]] || return 1
  if [[ "$2" == - ]]; then
    [[ -d "$1/openspec/changes/$3" ]] || compgen -G "$1/openspec/changes/archive/*-$3/" >/dev/null
  else
    git -C "$1" ls-tree -d --name-only "$2" -- openspec/changes/ openspec/changes/archive/ 2>/dev/null |
      grep -Eq "^openspec/changes/($3|archive/[0-9]{4}-[0-9]{2}-[0-9]{2}-$3)\$"
  fi
}

# ---- matrix

if [[ "$cmd" == matrix ]]; then
  ((nargs == 0)) || die "matrix takes options only"
  [[ -z "$at" || "$at" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}(T[0-9]{2}:[0-9]{2}:[0-9]{2}Z)?$ ]] ||
    die "--at takes a day, YYYY-MM-DD, or a UTC time, YYYY-MM-DDTHH:MM:SSZ"
  ((nroots)) || roots=(.)
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/skill-test.XXXXXX")"
  trap 'rm -rf "$tmp"' EXIT
  : >"$tmp/cases" # skill, case and current hash, tab-separated
  : >"$tmp/log"
  for r in "${roots[@]}"; do
    r="$(layer_root "$r")"
    for f in "$r"/evals/*.md; do
      [[ -f "$f" ]] || continue
      s="$(basename "$f" .md)"
      [[ -z "$only_skill" || "$only_skill" == "$s" ]] || continue
      d="$(skill_dir "$r" - "$s")"
      [[ -n "$d" ]] || continue
      h="$(hash_of "$r" - "$d" "evals/$s.md")"
      split_test "$f" "$tmp/split/$s" persistent | awk -F'\t' -v s="$s" -v h="$h" '$1 != "error" { print s "\t" $1 "\t" h }' >>"$tmp/cases"
    done
    if [[ -f "$r/$results" ]]; then cat "$r/$results" >>"$tmp/log"; fi
  done
  [[ -s "$tmp/cases" ]] || die "no persistent test under evals/${only_skill:+ for $only_skill}"
  jq -nRr --arg at "$at" --rawfile cases "$tmp/cases" '
    [$cases | split("\n")[] | select(length > 0) | split("\t") | {skill: .[0], case: .[1], hash: .[2]}] as $cs
    | [inputs | fromjson? | select(type == "object" and .kind != "change"
        and ($at == "" or (if ($at | length) == 10 then .date[0:10] else .date end) <= $at))] as $log
    | ($log | map("\(.model) · \(.effort)") | unique) as $cols
    | if ($cols | length) == 0 then "No persistent result in the logs." else
      ("| Skill | " + ($cols | join(" | ")) + " |"),
      ("|---|" + ($cols | map("---|") | join(""))),
      (($cs | map(.skill) | unique)[] as $s
       | [$cs[] | select(.skill == $s)] as $mine
       | "| \($s) | " + ([$cols[] as $col
           | [$mine[] as $c
              | ($log | map(select(.skill == $s and .case == $c.case and "\(.model) · \(.effort)" == $col)) | sort_by(.date) | last) as $l
              | {case: $c.case, line: $l, ok: ($l != null and $l.passes >= (($l.runs * 2 + 2) / 3 | floor)), old: ($l != null and $l.hash != $c.hash)}] as $r
           | [$r[] | select(.line != null and (.ok | not)) | .case] as $failed
           | [$r[] | select(.line == null) | .case] as $unrun
           | if ($r | map(select(.line != null)) | length) == 0 then "—" else
               "\($r | map(select(.ok)) | length)/\($r | length) \($r | map(.line.date // empty | .[0:10]) | max)"
               + (if ($failed | length) > 0 then ", fails " + ($failed | join(", ")) else "" end)
               + (if ($unrun | length) > 0 then ", not run " + ($unrun | join(", ")) else "" end)
               + (if any($r[]; .old) then ", old" else "" end)
             end] | join(" | ")) + " |")
      end' "$tmp/log"
  exit 0
fi

((nroots <= 1)) || die "$cmd takes one --root"

# ---- comment

if [[ "$cmd" == comment ]]; then
  ((nargs == 1)) && [[ "${args[0]}" =~ ^[1-9][0-9]*$ ]] || die "usage: skill-test.sh comment PR [--root DIR] [--print] [--from-base], with PR a pull request number"
  [[ -z "$model$effort$runs$kind$max_cost$at$only_skill" && "$keep" == false ]] || die "comment takes only PR, --root, --print and --from-base"
  command -v gh >/dev/null || die "comment needs gh"
  pr="${args[0]}"
  root="$(layer_root "${roots[0]:-.}")"
  g() { git -C "$root" "$@"; }
  [[ "$(g rev-parse --show-toplevel 2>/dev/null)" -ef "$root" ]] || die "$root is not the top level of its repository"
  # The pull request, as GitHub has it. Every value is checked before use; nothing in it runs.
  info="$(cd "$root" && gh pr view "$pr" --json url,baseRefName,baseRefOid,headRefOid)" || die "gh could not read pull request $pr"
  repo="$(jq -r '.url | capture("^https://[^/]+/(?<r>[^/]+/[^/]+)/pull/[0-9]+$").r // empty' <<<"$info")"
  base_ref="$(jq -r '.baseRefName // empty' <<<"$info")"
  base_oid="$(jq -r '.baseRefOid // empty' <<<"$info")" head_oid="$(jq -r '.headRefOid // empty' <<<"$info")"
  [[ -n "$repo" && "$base_oid" =~ ^[0-9a-f]{40}$ && "$head_oid" =~ ^[0-9a-f]{40}$ ]] || die "gh gave no repository, base or head for pull request $pr"
  g check-ref-format --branch "$base_ref" >/dev/null 2>&1 || die "pull request $pr has a base branch Git does not take"
  has() { g cat-file -e "$1^{commit}" 2>/dev/null; }
  has "$base_oid" || g fetch -q origin "refs/heads/$base_ref" || die "could not fetch $base_ref from origin"
  has "$head_oid" || g fetch -q origin "refs/pull/$pr/head" || die "could not fetch the head of pull request $pr from origin"
  has "$base_oid" && has "$head_oid" || die "origin does not have the base and head of pull request $pr"
  mb="$(g merge-base "$base_oid" "$head_oid")" || die "pull request $pr has no merge base with $base_ref"
  if [[ "$(g rev-parse -q --verify HEAD 2>/dev/null)" != "$head_oid" ]]; then
    echo "skill-test: the comment shows the pushed head of pull request $pr, ${head_oid:0:7}, not your HEAD" >&2
  fi
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/skill-test.XXXXXX")"
  trap 'rm -rf "$tmp"' EXIT
  g show "$mb:$results" >"$tmp/before" 2>/dev/null || : >"$tmp/before"
  g show "$head_oid:$results" >"$tmp/after" 2>/dev/null || : >"$tmp/after"
  awk 'FILENAME == ARGV[1] { seen[$0] = 1; next } !($0 in seen)' "$tmp/before" "$tmp/after" >"$tmp/added"
  # The lines new since your last skill-test comment on the pull request, read from the head its marker
  # names. With no such comment, or a head the branch no longer has, such as after a force-push, every
  # line the branch adds is new. Only comments you wrote count, so that no one else can hide a run.
  : >"$tmp/shown"
  since="the merge base"
  me="$(gh api user --jq .login 2>/dev/null)" || me=""
  if [[ "$from_base" == false && -n "$me" ]] && gh api --paginate "repos/$repo/issues/$pr/comments" >"$tmp/comments" 2>/dev/null; then
    last="$(jq -rs --arg me "$me" '[add // [] | .[] | select(.user.login == $me and (.body | type) == "string"
      and (.body | startswith("<!-- skill-test -->")))] | last | .body // ""
      | capture("<!-- head: (?<h>[0-9a-f]{40}) -->").h' "$tmp/comments" 2>/dev/null)" || last=""
    if [[ "$last" =~ ^[0-9a-f]{40}$ ]] && has "$last" && g merge-base --is-ancestor "$last" "$head_oid"; then
      g show "$last:$results" >"$tmp/shown" 2>/dev/null || :
      since="your last skill-test comment, at ${last:0:7}"
    fi
  fi
  echo "skill-test: the comment shows the runs pushed since $since" >&2
  awk 'FILENAME == ARGV[1] { seen[$0] = 1; next } !($0 in seen)' "$tmp/shown" "$tmp/added" >"$tmp/new"
  lines='[inputs | fromjson? | select(type == "object" and (.skill | type) == "string" and (.case | type) == "string"
    and (.passes | type) == "number" and (.runs | type) == "number" and .runs > 0)]'
  jq -nRc "$lines" "$tmp/before" >"$tmp/before.json"
  jq -nRc "$lines" "$tmp/new" >"$tmp/new.json"
  # The # title and effort of each change test the branch ran, as the head has it. A test the head no longer
  # has, and a run at another effort than the test now sets, get no row.
  echo '{}' >"$tmp/titles.json"
  jq -nRr "$lines"' | .[] | select(.kind == "change") | "\(.skill)\t\(.case)"' "$tmp/added" | sort -u |
    while IFS=$'\t' read -r s c; do
      [[ "$s" =~ $slug_re && "$c.md" =~ $change_re ]] || continue
      g show "$head_oid:evals/$s/$c.md" >"$tmp/case.md" 2>/dev/null || continue
      t="$(awk '/^# / { sub(/^# +/, ""); print; exit }' "$tmp/case.md")"
      [[ -n "$t" ]] || continue
      ef="$(frontmatter "$tmp/case.md" effort)" ef="${ef:-low}"
      jq --arg s "$s" --arg c "$c" --arg t "$t" --arg ef "$ef" '.[$s][$c] = {title: $t, effort: $ef}' "$tmp/titles.json" >"$tmp/titles.new"
      mv "$tmp/titles.new" "$tmp/titles.json"
    done
  # The persistent cases the head still has, by skill, so that a case removed or renamed, alone or with its
  # skill, shows no stale row.
  : >"$tmp/kept.tsv"
  while read -r s; do
    [[ "$s" =~ $slug_re ]] || continue
    g show "$head_oid:evals/$s.md" >"$tmp/case.md" 2>/dev/null || continue
    split_test "$tmp/case.md" "$tmp/kept-split/$s" persistent | awk -F'\t' -v s="$s" '$1 != "error" { print s "\t" $1 }' >>"$tmp/kept.tsv"
  done < <(g ls-tree --name-only "$head_oid" evals/ | sed -n 's|^evals/\(.*\)\.md$|\1|p')
  jq -Rn 'reduce (inputs | split("\t")) as [$s, $c] ({}; .[$s] += [$c])' "$tmp/kept.tsv" >"$tmp/kept.json"
  # A case gets a row when it has a new line. Its result and base run are its latest of all the branch adds.
  jq -nRr --slurpfile old "$tmp/before.json" --slurpfile titles "$tmp/titles.json" --slurpfile kept "$tmp/kept.json" \
    --slurpfile new "$tmp/new.json" --arg head "$head_oid" '
    def cell: tostring | gsub("[\r\n]+"; " ") | gsub("\\|"; "\\|");
    def key: [.kind, .skill, .case, .model, .effort] | map(tostring) | join("\u0000");
    def need: (2 * .runs + 2) / 3 | floor;
    '"$worse"'
    def pr: "\(.passes)/\(.runs)";
    $old[0] as $old | $titles[0] as $titles | $kept[0] as $kept | ($new[0] | map(key) | unique) as $fresh
    | '"$lines"' | map(select(if .kind == "change" then $titles[.skill][.case].effort == .effort else (.case as $c | $kept[.skill] // [] | index($c)) end))
    | map(select(key as $k | $fresh | index($k))) | group_by(key) | map(
        sort_by(.date) as $runs
        | ($runs | map(select(.ref != "base")) | last) as $h
        | ($runs | map(select(.ref == "base")) | last) as $base
        | select($h != null)
        | ($h.kind == "change") as $chg
        | ($h | need) as $need
        # Before: a change test'"'"'s base run, or the latest run of the same persistent case at the merge base.
        | (if $chg then $base elif $h.base then $h.base else ($old | map(select(key == ($h | key))) | sort_by(.date) | last) end) as $b
        | ($chg and $b != null) as $fix
        | (if ($chg | not) and $h.passes < $need and $b != null
             and (if $h.base then (worse($h.passes; $h.runs; $b.passes; $b.runs) | not) else $b.passes < ($b | need) end) then "➖"
           elif $h.passes < $need or ($fix and $h.passes * $b.runs <= $b.passes * $h.runs) then "❌"
           # One failed run more than the run before predicts is noise at 3 to 6 runs: flag only more.
           elif $b != null and ($h.runs - $h.passes) * $b.runs - ($b.runs - $b.passes) * $h.runs > $b.runs then "⚠️"
           else "✅" end) as $st
        | {st: $st, order: (if $chg then 0 else 1 end), skill: $h.skill, case: $h.case,
           shown: (if $chg then $titles[$h.skill][$h.case].title else $h.case end),
           kind: (if $chg then (if $fix then "fix" else "feature" end) else $h.kind end),
           result: ($h | pr), need: "\($need)/\($h.runs)",
           before: (if $b == null then "—" else ($b | pr) + (if $fix or $h.base then " at base" else "" end) end),
           show: ($chg or $st != "✅" or $b == null), why: ($h.why // ""),
           meta: "\($h.model | tostring | .[0:1] | ascii_upcase)\($h.model | tostring | .[1:]) · \($h.effort) effort", date: ($h.date // "" | tostring)})
    | select(length > 0)
    | sort_by(.order, .skill, .case) as $rows
    | ($rows | map(select(.show))) as $shown
    | (($rows | length) - ($shown | length)) as $hidden
    | "<!-- skill-test -->\n<!-- head: \($head) -->\n## 🧪 Skill tests: \(if any($rows[]; .st == "❌") then "❌ fail" else "✅ pass" end)\n\n"
      + (if ($shown | length) == 0 then "" else
          "| | Skill | Case | Kind | Result | Needed | Before |\n|---|---|---|---|---|---|---|\n"
          + ($shown | map("| \(.st) | \(.skill | cell) | \(.shown | cell) | \(.kind | cell) | \(.result) | \(.need) | \(.before) |") | join("\n"))
          + "\n\n" end)
      + ([$shown[] | select(.st != "✅" and .why != "") | "- **\(.shown | cell)** (\(.skill | cell)): \(.why | gsub("[\r\n]+"; " "))."]
          | if length == 0 then "" else join("\n") + "\n\n" end)
      + ([$rows[].meta] | unique | map(cell) | join("; ")) + " · " + ([$rows[].date[0:10]] | max | cell)
      + (if $hidden > 0 then " · \($hidden) other persistent tests passed as on master" else "" end)
      + (if any($rows[]; .st == "➖") then " · ➖ no worse than on master" else "" end)' "$tmp/added" >"$tmp/body"
  [[ -s "$tmp/body" ]] || die "pull request $pr adds no line to $results since $since; run its tests, commit $results and push first"
  if [[ "$print_only" == true ]]; then cat "$tmp/body"; exit 0; fi
  jq -n --rawfile body "$tmp/body" '{body: $body}' >"$tmp/request.json"
  gh api -X POST "repos/$repo/issues/$pr/comments" --input "$tmp/request.json" --jq .html_url
  exit 0
fi

# ---- check

if [[ "$cmd" == check ]]; then
  ((nargs <= 1)) || die "usage: skill-test.sh check [RANGE] [--root DIR]"
  [[ -z "$model$effort$runs$kind$max_cost$at$only_skill" && "$keep" == false ]] || die "check takes only RANGE and --root"
  root="$(layer_root "${roots[0]:-.}")"
  g() { git -C "$root" "$@"; }
  [[ "$(g rev-parse --show-toplevel 2>/dev/null)" -ef "$root" ]] || die "$root is not the top level of its repository"
  range="${args[0]:-}"
  if [[ -z "$range" ]]; then
    b="$(default_branch "$root")"
    [[ -n "$b" ]] || die "no default branch of origin; give a RANGE"
    range="$b..HEAD"
  fi
  [[ "$range" == *..* ]] || die "RANGE is a Git range such as origin/master..HEAD"
  start="${range%%..*}" end="${range#*..}"
  end="${end#.}"
  end="$(g rev-parse -q --verify "${end:-HEAD}^{commit}")" || die "no such commit: ${range#*..}"
  start="$(g rev-parse -q --verify "$start^{commit}")" || die "no such commit: ${range%%..*}"
  base="$(g merge-base "$start" "$end" 2>/dev/null)" || base="$start"
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/skill-test.XXXXXX")"
  trap 'rm -rf "$tmp"' EXIT
  : >"$tmp/problems"
  problem() { printf '%s\n' "$1" >>"$tmp/problems"; }

  # Every test file at the end of the range.
  mkdir -p "$tmp/tree"
  g archive "$end" -- evals 2>/dev/null | tar -x -C "$tmp/tree" 2>/dev/null || true
  skills_at_end="$(skill_dirs "$root" "$end")"
  has_skill() {
    [[ -f "$tmp/tree/evals/fixtures/skills/$1/SKILL.md" ]] ||
      awk -v n="$1" '{ k = split($0, p, "/") } p[k] == n { f = 1 } END { exit !f }' <<<"$skills_at_end"
  }
  # A fixture: other than none names a setup script of evals/fixtures/.
  check_fixture() { # file rel
    local fx
    fx="$(frontmatter "$1" fixture)"
    [[ -z "$fx" || "$fx" == none || ! "$fx" =~ $slug_re || -f "$tmp/tree/evals/fixtures/$fx.sh" ]] ||
      problem "$2: fixture: $fx names no evals/fixtures/$fx.sh"
  }
  for f in "$tmp"/tree/evals/*.md; do
    [[ -f "$f" ]] || continue
    s="$(basename "$f" .md)"
    if ! has_skill "$s"; then problem "evals/$s.md: no skill named $s in skills/, .agents/skills/ or evals/fixtures/skills/; a skill's test goes with it"; continue; fi
    check_fixture "$f" "evals/$s.md"
    split_test "$f" "$tmp/split/$s" persistent >"$tmp/list"
    { grep $'^error\t' "$tmp/list" | cut -f2- || true; grep -v $'^error\t' "$tmp/list" | lint_cases "$tmp/split/$s" "$s"; } |
      sed "s#^#evals/$s.md: #" >>"$tmp/problems"
    mkdir -p "$tmp/cases"
    grep -v $'^error\t' "$tmp/list" >"$tmp/cases/$s" || true
  done
  # A fix test that the range adds needs a copy in the same range, as the skill-tests skill says.
  added="$(g diff --name-only --no-renames --diff-filter=A "$base" "$end" -- evals)"
  for f in "$tmp"/tree/evals/*/*; do
    [[ -e "$f" ]] || continue
    s="$(basename "$(dirname "$f")")" n="$(basename "$f")" rel="evals/$s/$n"
    if [[ "$s" == changes ]]; then problem "$rel: evals/changes/ is the old place; move it to evals/<skill>/<timestamp>.md in the format of the skill-tests skill"; continue; fi
    [[ "$s" != results && "$s" != fixtures ]] || continue
    if ! [[ "$n" =~ $change_re ]]; then problem "$rel: a change test is named <YYYYMMDDTHHMMZ>.md, from date -u +%Y%m%dT%H%MZ, or with seconds when two fall in one minute"; continue; fi
    if ! has_skill "$s"; then problem "$rel: no skill named $s in skills/, .agents/skills/ or evals/fixtures/skills/"; continue; fi
    check_fixture "$f" "$rel"
    k="$(frontmatter "$f" kind)" e="$(frontmatter "$f" expect)" ch="$(frontmatter "$f" change)"
    [[ "$k" == feature || "$k" == fix ]] || problem "$rel: its frontmatter needs kind: feature or kind: fix"
    [[ -z "$e" || "$e" == skip ]] || problem "$rel: expect: takes only skip; a change test expects a load without it"
    [[ -z "$ch" ]] || change_exists "$root" "$end" "$ch" || problem "$rel: change: $ch names no folder of openspec/changes/, active or archived; write none when the change alters no requirement"
    split_test "$f" "$tmp/split/$s-$n" change >"$tmp/list"
    { grep $'^error\t' "$tmp/list" | cut -f2- || true; grep -v $'^error\t' "$tmp/list" | lint_cases "$tmp/split/$s-$n" "$s"; } |
      sed "s#^#$rel: #" >>"$tmp/problems"
    if [[ "$k" == fix ]] && grep -qxF "$rel" <<<"$added" && [[ -f "$tmp/split/$s-$n/${n%.md}/prompt.md" ]]; then
      # A fix test that checks only that the skill loads may be copied as a trigger case, and one that
      # expects no load is copied as a skip case.
      copy_kinds='^(behavior|trigger)$' want="a ## behavior: case, or a ## trigger case when it checks only the load,"
      [[ "$e" != skip ]] || copy_kinds='^skip$' want="a ## skip case"
      p="$(prompt_text "$tmp/split/$s-$n/${n%.md}/prompt.md")" copied=""
      while IFS=$'\t' read -r c ck; do
        [[ "$ck" =~ $copy_kinds && -f "$tmp/split/$s/$c/prompt.md" ]] || continue
        if [[ "$(prompt_text "$tmp/split/$s/$c/prompt.md")" == "$p" ]]; then copied=1; break; fi
      done < <(cat "$tmp/cases/$s" 2>/dev/null || true)
      [[ -n "$copied" ]] ||
        problem "$rel: a fix test needs a copy in evals/$s.md, $want with the same prompt, in the pull request or commit that lands the fix"
    fi
  done

  # Each skill whose own files changed in the range.
  log="$tmp/$results"
  g show "$end:$results" >"$log" 2>/dev/null || : >"$log"
  if g cat-file -e "$end:evals/log.jsonl" 2>/dev/null; then
    problem "evals/log.jsonl: results now go in $results at the layer root; append its lines there and delete it"
  fi
  index=""
  if g cat-file -e "$end:vendor/index.tsv" 2>/dev/null; then index="$tmp/index.tsv"; g show "$end:vendor/index.tsv" >"$index"; fi
  fixbase=""
  b="$(default_branch "$root")"
  if [[ -n "$b" ]]; then fixbase="$(g merge-base "$b" "$end" 2>/dev/null)" || fixbase=""; fi
  while IFS= read -r d; do
    [[ -n "$d" ]] || continue
    s="$(basename "$d")"
    [[ "$(hash_of "$root" "$end" "$d")" != "$(hash_of "$root" "$base" "$d")" ]] || continue
    nested="$(grep -F "$d/" <<<"$skills_at_end" | grep -v -x -F "$d" || true)"
    unskipped=""
    for c in $(g rev-list --no-merges "$base..$end" -- "$d"); do
      own=0
      while IFS= read -r f; do
        [[ -n "$f" && "$f" != "$d/agents/openai.yaml" ]] || continue
        if [[ -z "$nested" ]] || ! awk -v f="$f" 'index(f, $0 "/") == 1 { hit = 1 } END { exit !hit }' <<<"$nested"; then own=1; break; fi
      done < <(g diff-tree --no-commit-id --name-only -r --no-renames --root "$c" -- "$d")
      ((own)) || continue
      g log -1 --format='%(trailers:key=Skill-test,valueonly,unfold)' "$c" | grep -Eqi '^skip \([^)]+\)[[:space:]]*$' ||
        unskipped="$unskipped $(g rev-parse --short "$c")"
    done
    [[ -n "$unskipped" ]] || continue
    if ! g show "$end:$d/SKILL.md" | no_trigger_skill "$index" "$s"; then
      kinds=""
      [[ ! -f "$tmp/tree/evals/$s.md" ]] || kinds="$(split_test "$tmp/tree/evals/$s.md" "$tmp/kinds/$s" persistent | cut -f2)"
      grep -qx trigger <<<"$kinds" || problem "$s: evals/$s.md has no ## trigger case"
      grep -qx skip <<<"$kinds" || problem "$s: evals/$s.md has no ## skip case"
    fi
    found="" why=""
    for f in "$tmp/tree/evals/$s"/*.md; do
      [[ -f "$f" ]] || continue
      n="evals/$s/$(basename "$f")" id="$(basename "$f" .md)"
      [[ "$(basename "$f")" =~ $change_re ]] || continue
      ! landed "$root" "$n" || continue
      if [[ -z "$(frontmatter "$f" change)" ]]; then why="$why; $n has no change:, the OpenSpec change or none"; continue; fi
      want="$(hash_of "$root" "$end" "$d" "$n")"
      ef="$(frontmatter "$f" effort)" ef="${ef:-low}"
      head="$(latest "$log" '.kind == "change" and .skill == $s and .case == $id and .ref == "head" and .hash == $h
        and .model == "haiku" and .effort == $ef and .runs == 6' --arg s "$s" --arg id "$id" --arg h "$want" --arg ef "$ef")"
      if [[ -z "$head" ]]; then why="$why; $n has no 6-run haiku, $ef result line for the skill and test as they are; run skill-test.sh run $n"; continue; fi
      hp="$(jq -r .passes <<<"$head")"
      if ((hp < 4)); then why="$why; $n passed $hp of 6, under 4"; continue; fi
      if [[ "$(frontmatter "$f" kind)" == fix ]]; then
        bd=""
        [[ -z "$fixbase" ]] || bd="$(skill_dir "$root" "$fixbase" "$s")"
        if [[ -z "$bd" ]]; then why="$why; $n is a fix, but the default branch has no $s to compare with"; continue; fi
        bh="$({ skill_blobs "$root" "$fixbase" "$bd"; skill_blobs "$root" "$end" "$d" "$n" | grep -F "$n "; } | hash_lines)"
        bp="$(latest "$log" '.kind == "change" and .skill == $s and .case == $id and .ref == "base" and .hash == $h' --arg s "$s" --arg id "$id" --arg h "$bh" | jq -r '.passes // empty')"
        if [[ -z "$bp" ]]; then why="$why; $n is a fix with no result line for the base as it is"; continue; fi
        if ((bp >= hp)); then why="$why; $n is a fix whose base passed $bp of 6, not fewer than the head's $hp"; continue; fi
      fi
      found="$n"
      break
    done
    [[ -n "$found" ]] ||
      problem "$s: changed in$unskipped with no passing change test${why}. Write evals/$s/<YYYYMMDDTHHMMZ>.md and run it, or give each such commit the trailer Skill-test: skip (<reason>)"
  done <<<"$skills_at_end"

  if [[ -s "$tmp/problems" ]]; then
    cat "$tmp/problems"
    exit 1
  fi
  exit 0
fi

# ---- run

root="${roots[0]:-}"
change_file=""
if ((nargs == 1)) && [[ "${args[0]}" == *.md && -f "${args[0]}" ]]; then
  change_file="$(cd "$(dirname "${args[0]}")" && pwd -P)/$(basename "${args[0]}")"
  [[ "$(basename "$(dirname "$(dirname "$change_file")")")" == evals ]] || die "a change test lives in evals/<skill>/"
  [[ -n "$root" ]] || root="$(dirname "$(dirname "$(dirname "$change_file")")")"
fi
root="$(layer_root "${root:-.}")"
plugin="$(jq -r .name "$root/.claude-plugin/plugin.json")"
[[ "$jobs" =~ ^[1-8]$ ]] || die "--jobs must be 1 to 8"
[[ -z "$max_cost" || "$max_cost" =~ ^[0-9]+(\.[0-9]+)?$ ]] || die "--max-cost takes a number of US dollars"
[[ -z "$at$only_skill" ]] || die "run takes no --at or --skill; name skills as arguments"

change_kind="" change_name="" change_expect="" test_rel="" confirm=false
if [[ -n "$change_file" ]]; then
  [[ -z "$model$effort$runs$kind$max_cost" ]] || die "a change test always runs 6 times on haiku, at the effort: of its frontmatter or low; it takes no --model, --effort, --runs, --kind or --max-cost"
  model=haiku runs=6
  effort="$(frontmatter "$change_file" effort)" effort="${effort:-low}"
  [[ "$effort" =~ ^(low|medium|high|xhigh|max)$ ]] || die "$change_file: effort: takes low, medium, high, xhigh or max"
  test_rel="${change_file#"$root"/}"
  [[ "$test_rel" =~ ^evals/[^/]+/[^/]+$ ]] || die "$change_file is not under $root/evals/<skill>/"
  [[ "$(basename "$test_rel")" =~ $change_re ]] || die "a change test is named <YYYYMMDDTHHMMZ>.md, from date -u +%Y%m%dT%H%MZ"
  ! landed "$root" "$test_rel" || die "$test_rel has landed on the default branch; write a new change test for a new change"
  change_kind="$(frontmatter "$change_file" kind)" change_name="$(frontmatter "$change_file" change)"
  [[ "$change_kind" == feature || "$change_kind" == fix ]] || die "$test_rel needs kind: feature or kind: fix in its frontmatter"
  [[ -n "$change_name" ]] || die "$test_rel needs change: in its frontmatter: the OpenSpec change, or none"
  change_exists "$root" - "$change_name" || die "$test_rel: change: $change_name names no folder of openspec/changes/; write none when the change alters no requirement"
  change_expect="$(frontmatter "$change_file" expect)"
  [[ -z "$change_expect" || "$change_expect" == skip ]] || die "$test_rel: expect: takes only skip"
  selected=("$(basename "$(dirname "$test_rel")")")
else
  [[ -n "$runs" ]] || confirm=true
  model="${model:-haiku}" effort="${effort:-low}" runs="${runs:-3}"
  [[ "$runs" =~ ^[1-9][0-9]*$ ]] || die "--runs must be a positive number"
  [[ -z "$kind" || "$kind" =~ ^(trigger|skip|behavior)$ ]] || die "--kind is trigger, skip or behavior"
  selected=()
  if ((nargs)); then
    for s in "${args[@]}"; do
      [[ -f "$root/evals/$s.md" ]] || die "no evals/$s.md for skill $s"
      selected+=("$s")
    done
  else
    for f in "$root"/evals/*.md; do [[ ! -f "$f" ]] || selected+=("$(basename "$f" .md)"); done
  fi
  ((${#selected[@]})) || die "no persistent test under $root/evals/"
fi

# claude plugin eval denies the agent's Bash all writes to /tmp, /var/tmp and /dev/shm. On Linux that covers the
# run's own folder when it is in one of them, so a commit, or any other write, fails there:
# https://github.com/anthropics/claude-code/issues/119349. So on Linux everything goes in the user's cache.
work_in="${TMPDIR:-/tmp}"
if [[ "$(uname -s)" == Linux ]]; then
  work_in="${XDG_CACHE_HOME:-$HOME/.cache}"
  mkdir -p "$work_in"
fi
work="$(mktemp -d "$work_in/skill-test.XXXXXX")"
# The sandbox grants reads by resolved path, and on a Mac the temporary folder is behind a symlink.
work="$(cd "$work" && pwd -P)"
if [[ "$keep" == true ]]; then echo "skill-test: keeping $work" >&2; else trap 'rm -rf "$work"' EXIT; fi
run_env=() # what the runs of claude plugin eval need in their environment on Linux
if [[ "$(uname -s)" == Linux ]]; then
  mkdir "$work/runs"
  run_env=(TMPDIR="$work/runs")
  case "$work" in
    /tmp/* | /var/tmp/* | /dev/shm/*)
      echo "skill-test: warning: $work is read-only in the sandbox; a test whose agent writes with Bash, such as a commit, will fail. Set XDG_CACHE_HOME to a folder outside /tmp, /var/tmp and /dev/shm" >&2 ;;
  esac
fi

# The layer alone, from the working tree or another folder that holds it: no vendored plugin and no
# dependencies. With a second argument of repo, its repository skills sit beside its own skills, for the tests
# of a repository skill; in real use they are never plugin skills, and one such as propose-changes would take
# over the prompts of every other test. With fixture, the test-only skills of evals/fixtures/skills/ sit there
# instead, for their own tests.
build_copy() { # dest [repo|fixture|public] [source]
  local d n from="${3:-$root}" added
  rsync -a --exclude .git --exclude node_modules --exclude /vendor --exclude /evals --exclude "/$results" "$from/" "$1/"
  jq 'del(.dependencies)' "$1/.claude-plugin/plugin.json" >"$1/manifest.json"
  mv "$1/manifest.json" "$1/.claude-plugin/plugin.json"
  # The fixture's bin/ goes first on the PATH of the agent's Bash tool. The PATH of this process never reaches
  # it, so a SessionStart hook of the copy, which may write to CLAUDE_ENV_FILE, puts it there. The agent did
  # not find a bin/ outside the copy, so bin/ and the data of its gh are copied into it. The hook also passes on
  # the variables that a test's setup script wrote to $HOME/.session-env.
  mkdir -p "$1/hooks" "$1/fixture-bin"
  rsync -a "$work/fixture/bin" "$work/fixture/gh" "$work/fixture/python" "$1/fixture-bin/"
  [[ -f "$1/hooks/hooks.json" ]] || echo '{"hooks":{}}' >"$1/hooks/hooks.json"
  jq --arg c "{ printf 'export PATH=\"%s:\$PATH\"\\n' '$1/fixture-bin/bin'; [ ! -f \"\$HOME/.session-env\" ] || cat \"\$HOME/.session-env\"; } >>\"\$CLAUDE_ENV_FILE\"" \
    '.hooks.SessionStart = [{hooks: [{type: "command", command: $c}]}] + (.hooks.SessionStart // [])' \
    "$1/hooks/hooks.json" >"$1/hooks.new"
  mv "$1/hooks.new" "$1/hooks/hooks.json"
  jq --arg c "[ ! -f \"\$HOME/.user-instructions.md\" ] || { echo \"Contents of ~/.claude/CLAUDE.md (the user's own instructions for all projects):\"; echo; cat \"\$HOME/.user-instructions.md\"; }" \
    '.hooks.SessionStart += [{hooks: [{type: "command", command: $c}]}]' "$1/hooks/hooks.json" >"$1/hooks.new"
  mv "$1/hooks.new" "$1/hooks/hooks.json"
  # claude plugin eval loads one plugin, so a hook runs what the session hook of the made-up layer plugins that
  # a test's setup script names would run, each from its own folder. A source from before skill config has none.
  for d in "$from"/evals/fixtures/layers/*/; do
    [[ -d "$d" ]] || continue
    n="$1/fixture-layers/$(basename "$d")"
    mkdir -p "$n/scripts"
    rsync -a "$d" "$n/"
    cp "$1/scripts/session-context.sh" "$1/scripts/skills.sh" "$1/scripts/skill-config.sh" "$n/scripts/"
  done
  if [[ -d "$1/fixture-layers" ]]; then
    jq --arg c "[ ! -f \"\$HOME/.session-layers\" ] || while read -r n; do \"$1/fixture-layers/\$n/scripts/session-context.sh\"; \"$1/fixture-layers/\$n/scripts/skill-config.sh\" --register; done <\"\$HOME/.session-layers\"" \
      '.hooks.SessionStart += [{hooks: [{type: "command", command: $c}]}]' "$1/hooks/hooks.json" >"$1/hooks.new"
    mv "$1/hooks.new" "$1/hooks/hooks.json"
  fi
  [[ -n "${2:-}" && "$2" != public ]] || return 0
  added="$from/.agents/skills"
  [[ "$2" != fixture ]] || added="$from/evals/fixtures/skills"
  for d in "$added"/*/; do
    [[ -f "$d/SKILL.md" ]] || continue
    n="$(basename "$d")"
    [[ -z "$(find "$1/skills" -path "*/$n/SKILL.md" 2>/dev/null | head -1)" ]] || die "the plugin already has a skill named $n, like ${d#"$from"/}"
    mkdir -p "$1/skills"
    rsync -a "$d" "$1/skills/$n/"
  done
}

esc() { sed 's/[][\.*^$+?(){}|/]/\\&/g' <<<"$1"; } # a name as a literal in a regex

# The generated grader. The trace is the session as JSON, one message per line. A Skill call holds
# "skill":"<plugin>:<skill>", a Read that succeeded "filePath":".../<skill>/SKILL.md", and a Bash command that
# names that file, such as cat, "command":"...". A command that builds the name, such as a loop over skill
# names, never holds it, so the top of the skill's frontmatter in the command's output counts too. A skip case
# matches the Read's input, "file_path", so that a failed attempt to load counts too.
write_loaded() { # case-dir skill kind, where kind skip means the skill must not load
  # A behavior case also counts a read of the skill's references: another skill can send the agent straight to one.
  local s p file='SKILL\.md' key=filePath cmd='"command":"(?:[^"\\]|\\.)*'
  s="$(esc "$2")" p="$(esc "$plugin")"
  [[ "$3" != skip ]] || key=file_path
  [[ "$3" != behavior ]] || file='(?:SKILL|references/[^"/]+)\.md'
  {
    echo "---"
    echo "type: regex"
    echo "target: trace"
    [[ "$3" != skip ]] || echo "match: not_contains"
    printf "pattern: '\"skill\":\"%s:%s\"|\"%s\":\"[^\"]*/%s/%s\"|%s/%s/SKILL\\\\.md|\\\\\\\\nname: %s\\\\\\\\ndescription:'\n" "$p" "$s" "$key" "$s" "$file" "$cmd" "$s" "$s"
    echo "---"
  } >"$1/graders/loaded.md"
}

# The fixture: a copy of evals/fixtures/ that every case's scaffold builds its repository from.
fixture_src="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/evals/fixtures"
[[ -x "$fixture_src/repo.sh" ]] || die "no fixture: $fixture_src/repo.sh is missing or not executable"
rsync -a "$fixture_src/" "$work/fixture/"

# On a Mac whose first git is the Xcode shim, which fails in the sandbox, the fixture's bin/ holds a script
# that runs the next git; a symlink to it did not resolve in the sandbox. build_copy puts a copy of bin/ first
# on the agent's PATH.
mkdir -p "$work/fixture/bin"
if [[ "$(uname -s)" == Darwin && "$(command -v git || true)" == /usr/bin/git ]]; then
  real_git="$(type -ap git | grep -vx /usr/bin/git | head -n 1 || true)"
  if [[ -n "$real_git" ]]; then
    # A clone, fetch or push of a local remote starts the other two by name, and finds the shim's first.
    for c in git git-upload-pack git-receive-pack; do
      printf '#!/bin/sh\nexec %q "$@"\n' "$(dirname "$real_git")/$c" >"$work/fixture/bin/$c"
      chmod +x "$work/fixture/bin/$c"
    done
  else
    echo "skill-test: warning: the only git is the Xcode shim, which fails in the sandbox; a test that runs git will fail" >&2
  fi
fi

# The app's own Python, with what its pyproject.toml asks for, since the sandbox can install nothing. An agent that
# cannot run the tests spends its reply on that.
app_python() {
  local py deps
  py="$(type -ap python3 | { [[ "$(uname -s)" == Darwin ]] && grep -vx /usr/bin/python3 || cat; } | head -n 1)"
  [[ -n "$py" ]] || return 1
  "$py" -m venv "$work/fixture/python" || return 1
  deps="$(sed -n -e 's/^dependencies = \[\(.*\)\]$/\1/p' -e 's/^test = \[\(.*\)\]$/\1/p' "$work/fixture/app/pyproject.toml" | tr -d '" ' | tr ',' '\n')"
  # shellcheck disable=SC2086 # one word per package
  "$work/fixture/python/bin/python3" -m pip install -q --disable-pip-version-check $deps || return 1
}
if app_python >"$work/python.log" 2>&1; then
  printf '#!/bin/sh\nexec "$(dirname "$0")/../python/bin/python3" "$@"\n' >"$work/fixture/bin/python3"
  cp "$work/fixture/bin/python3" "$work/fixture/bin/python"
  printf '#!/bin/sh\nexec "$(dirname "$0")/python3" -m pytest "$@"\n' >"$work/fixture/bin/pytest"
  chmod +x "$work/fixture/bin/"{python3,python,pytest}
else
  mkdir -p "$work/fixture/python"
  echo "skill-test: warning: no Python with the made-up app's packages, so an agent cannot run its tests: $(tail -n 1 "$work/python.log")" >&2
fi

# The script behind an "Instructions:" line and the text it reads, from this plugin as it is now, for base runs too.
mkdir -p "$work/instructions/scripts" "$work/instructions/skills/setup-stack"
cp "$(dirname "$fixture_src")/../scripts/setup-instructions.sh" "$work/instructions/scripts/"
cp -R "$(dirname "$fixture_src")/../skills/setup-stack/references" "$work/instructions/skills/setup-stack/"

write_scaffold() { # case-dir name [setup] [answers]: a case.yaml whose scaffold builds the fixture repository in the
  # run's folder, unless setup is none, writes the user's instructions for the answers, then runs the layer's
  # evals/fixtures/<setup>.sh there
  local answers
  printf 'schema_version: "1.1"\nname: %s\ncontext:\n  scaffold_script: scaffold.sh\n' "$2" >"$1/case.yaml"
  {
    printf '#!/usr/bin/env bash\nset -e\n'
    [[ "${3:-}" == none ]] || printf 'bash %q %q\n' "$work/fixture/repo.sh" "$work/fixture"
    if [[ -n "${4:-}" ]]; then
      read -ra answers <<<"$4"
      printf 'bash %q write "$HOME/.user-instructions.md"' "$work/instructions/scripts/setup-instructions.sh"
      printf ' %q' "${answers[@]}"
      echo
    fi
    [[ -z "${3:-}" || "$3" == none ]] || printf 'exec bash %q\n' "$work/setup/$3.sh"
  } >"$1/scaffold.sh"
  chmod +x "$1/scaffold.sh"
}

# The answers on a prompt's "Instructions: <answers>" line, its first after the frontmatter.
instructions_of() { # prompt.md
  awk 'NR == 1 && /^---[[:space:]]*$/ { fm = 1; next } fm && /^---[[:space:]]*$/ { fm = 0; next }
    !fm && NF { if (sub(/^Instructions: /, "")) print; exit }' "$1"
}

stage() { # skill test-file mode plugin-dir -> prints "skill<TAB>case<TAB>kind" for each case staged
  local s="$1" f="$2" mode="$3" dest="$4/evals/$1" list lint c k lk first fx answers
  list="$(split_test "$f" "$dest" "$mode")"
  if grep -q $'^error\t' <<<"$list"; then
    grep $'^error\t' <<<"$list" | cut -f2- | sed "s#^#${f#"$root"/}: #" >&2
    die "fix the test file first"
  fi
  lint="$(lint_cases "$dest" "$s" <<<"$list")"
  [[ -z "$lint" ]] || { sed "s#^#${f#"$root"/}: #" <<<"$lint" >&2; die "fix the test file first"; }
  fx="$(frontmatter "$f" fixture)"
  if [[ -n "$fx" && "$fx" != none ]]; then
    [[ -f "$root/evals/fixtures/$fx.sh" ]] || die "${f#"$root"/}: fixture: $fx names no evals/fixtures/$fx.sh"
    mkdir -p "$work/setup"
    # All of them, because one may run another.
    cp "$root/evals/fixtures/"*.sh "$work/setup/"
  fi
  while IFS=$'\t' read -r c k; do
    [[ -n "$c" ]] || continue
    if [[ -n "$kind" && "$k" != "$kind" ]]; then rm -rf "${dest:?}/$c"; continue; fi
    mkdir -p "$dest/$c/graders"
    lk="$k" # what the loaded grader expects: a change test with expect: skip expects no load, like a skip case
    [[ "$k" != change || "$change_expect" != skip ]] || lk=skip
    answers="$(instructions_of "$dest/$c/prompt.md")"
    if [[ -n "$answers" ]]; then
      "$work/instructions/scripts/setup-instructions.sh" show $answers >/dev/null || die "${f#"$root"/}: $c has a bad Instructions: line"
      awk '!cut && /^Instructions: / { cut = 1; next } { print }' "$dest/$c/prompt.md" >"$dest/$c/prompt.new"
      mv "$dest/$c/prompt.new" "$dest/$c/prompt.md"
    fi
    # A prompt that starts with the skill's own command loads the skill itself, and the trace shows no load.
    first="$(awk 'NR == 1 && /^---[[:space:]]*$/ { fm = 1; next } fm && /^---[[:space:]]*$/ { fm = 0; next }
      !fm && NF { print; exit }' "$dest/$c/prompt.md")"
    # The user's instructions can hold the rule themselves, so there what the agent does counts, not what it read.
    [[ "$lk" != skip && "$first " == "/$plugin:$s "* || "$k" == behavior && -n "$answers" ]] || write_loaded "$dest/$c" "$s" "$lk"
    if [[ "$k" == trigger || "$k" == skip ]] && ! head -n 1 "$dest/$c/prompt.md" | grep -q '^---[[:space:]]*$'; then
      { printf -- '---\nmax_turns: 6\nallowed_tools: [Read, Glob, Grep, Skill]\ndisallowed_tools: [Bash]\n---\n'; cat "$dest/$c/prompt.md"; } >"$dest/$c/prompt.new"
      mv "$dest/$c/prompt.new" "$dest/$c/prompt.md"
    fi
    [[ "$fx" == none && -z "$answers" ]] || write_scaffold "$dest/$c" "$s/$c" "$fx" "$answers"
    printf '%s\t%s\t%s\n' "$s" "$c" "$k"
  done <<<"$list"
}

# Each skill is staged in the copy of its kind: a repository skill's tests in one that holds the repository
# skills, a test-only skill's in one that holds the test-only skills, every other test in one that holds
# neither. Each copy gets one call of claude plugin eval.
groups=()
for s in "${selected[@]}"; do
  d="$(skill_dir "$root" - "$s")"
  [[ -n "$d" ]] || die "no skill named $s in skills/, .agents/skills/ or evals/fixtures/skills/"
  case "$d" in .agents/skills/*) g=repo ;; evals/fixtures/skills/*) g=fixture ;; *) g=public ;; esac
  if [[ ! -d "$work/plugin-$g" ]]; then
    build_copy "$work/plugin-$g" "$g"
    : >"$work/cases-$g"
    groups+=("$g")
  fi
  if [[ -n "$change_file" ]]; then
    stage "$s" "$change_file" change "$work/plugin-$g" >>"$work/cases-$g"
  else
    stage "$s" "$root/evals/$s.md" persistent "$work/plugin-$g" >>"$work/cases-$g"
  fi
done
cat "$work"/cases-* >"$work/cases"
[[ -s "$work/cases" ]] || die "no case to run${kind:+ of kind $kind}"

# Read is granted by name, because the sandbox otherwise denied most reads of the plugin's own files in a case
# that allows Bash. A case still gets only the tools that its frontmatter allows. The web stays off for the
# whole call unless the frontmatter of one of its cases lists WebSearch or WebFetch.
claude_eval() { # plugin-dir [runs] -> prints the result folder
  local res
  mkdir -p "$root/evals/results"
  res="$(mktemp -d "$root/evals/results/$(date -u +%Y%m%dT%H%M%SZ)-XXXX")"
  local extra=() allow=(Read Bash Edit Write) disallow=(Agent Task WebFetch WebSearch)
  if grep -rqE '^allowed_tools:.*Web(Search|Fetch)' "$1/evals" --include=prompt.md; then
    allow+=(WebFetch WebSearch) disallow=(Agent Task)
  fi
  [[ -z "$max_cost" ]] || extra+=(--max-cost-usd "$max_cost")
  [[ "$keep" == false ]] || extra+=(--keep-temp)
  env CLAUDE_CODE_EFFORT_LEVEL="$effort" ${run_env[@]+"${run_env[@]}"} claude plugin eval "$1" \
    --model "$model" --runs "${2:-$runs}" --concurrency "$jobs" --ablation none --no-publish --trust-plugin --threshold 0 --scaffold \
    --judge-model sonnet --allow-tools "${allow[@]}" --disallow-tools "${disallow[@]}" \
    --output-dir "$res/raw" --report "$res/report.html" --json "$res/result.json" ${extra[@]+"${extra[@]}"} >&2 || true
  [[ -f "$res/result.json" ]] || die "claude plugin eval wrote no result; see above"
  printf '%s\n' "$res"
}

log="$root/$results"
touch "$log"
commit="$(git -C "$root" rev-parse --short HEAD 2>/dev/null || echo none)"
fails=0 total_cost=0 last_passes=0 base_hash=""

# counts FILE DIR: prints the passes, runs, cost and seconds of the case at DIR in the result file FILE.
counts() {
  jq -r --arg d "$2" '[.cases[] | select(.dir == $d) | .arms.with[]] |
    "\(map(select(.passed == true and (.error == null or (.error | test("maximum number of turns"))))) | length) \(length) \(map(.costUsd + (.judgeCostUsd // 0)) | add // 0) \(map(.durationSeconds // 0) | add // 0)"' "$1"
}

# why FILE DIR: prints in prose why the failing runs of the case at DIR in the result file FILE failed, or
# nothing when no run failed: at most two reasons joined by "; ", each with the number of runs it holds for. The
# root cause comes first: whether the skill loaded, from the generated "loaded" grader. The other reasons follow
# from the most runs to the fewest. A check that something is absent says that it was there. When the judge voted
# no in a run whose skill loaded as it should, and the file keeps no reason of the judge, a last sentence says
# that the root cause needs a read of the trace.
why() {
  jq -r --arg d "$2" '
    def code: gsub("[\r\n]+"; " ") | if length > 160 then .[0:160] + "…" else . end
      | if contains("`") then "`` " + . + " ``" else "`" + . + "`" end;
    def reason: (.explanation // "") | if test("^judge votes:") then "" else . end;
    .cases[] | select(.dir == $d) | .arms.with as $runs
    | (.graders // [] | map({(.name): .}) | add // {}) as $defs
    | ([$runs[] | select(.error != null and (.error | test("maximum number of turns") | not))] | length) as $errors
    | [$runs[] | (.graders // []) as $all | $all[] | select(.passed == false)
        | . + {unloaded: any($all[]; .name == "loaded" and .passed == false)}] as $failed
    | [$failed | group_by(.name)[]
        | .[0].name as $name | $defs[$name] as $def | ($def.config // {}) as $c | length as $n
        | {n: $n, loaded: ($name == "loaded"), text: (
            (if $name == "loaded" then
               if $c.match == "not_contains" then "the skill was loaded, but should not be," else "the skill was not loaded" end
             elif $def.type == "llm" then
               "the judge voted no on \"" + (($c.criteria // "") | split("\n")[0] | .[0:200]) + "\""
               + (first(.[] | reason | select(. != "")) // "" | if . == "" then "" else ", because " + (gsub("[\r\n]+"; " ") | .[0:200]) + "," end)
             elif $def.type == "regex" then
               (if $c.target == "trace" then "the session" else "the last message" end) as $where
               | if $c.match == "not_contains" then $where + " has text that it must not have, " + ($c.pattern | code) + ","
                 elif ($name | startswith("reads-")) then
                   "the agent did not read " + ($c.pattern | capture("\\(\\?:(?<path>.*?)\\)\\|\"command\"") // {path: $c.pattern} | .path | code)
                 else $where + " lacks " + ($c.pattern | code) end
             elif $def.type == "tool_used" then
               "the agent did not call " + $c.tool + (if $c.input_match then " with " + ($c.input_match | code) else "" end)
             else "the check " + $name + " failed" end)
            + " in \($n) of \($runs | length) runs")}] as $reasons
    | ([if $errors > 0 then {n: $errors, loaded: false, text: ("the run stopped on an error, "
          + (first($runs[].error | select(. != null and (test("maximum number of turns") | not))) | code) + ", in \($errors) of \($runs | length) runs")}
        else empty end] + $reasons
       | sort_by([(.loaded | not), -.n]) | .[0:2] | map(.text) | join("; "))
    + (if any($failed[]; $defs[.name].type == "llm" and (.unloaded | not) and reason == "")
       then ". The judge gave no reason, so the root cause needs a read of a failing run'"'"'s trace, which a rerun with --keep-temp keeps" else "" end)
    | select(. != "")' "$1"
}

# rerun_failed GROUP RESULT-DIR: runs each persistent case of GROUP that is under 2 of 3 runs 9 more times,
# added to RESULT-DIR/result.json, and 12 times in the layer at the merge base, in RESULT-DIR/base.json.
rerun_failed() {
  local g="$1" res="$2" s c p n b mb="" more
  mv "$work/plugin-$g/evals" "$work/evals-$g"
  while IFS=$'\t' read -r s c _; do
    read -r p n _ < <(counts "$res/result.json" "evals/$s/$c")
    ((p * 3 < n * 2)) || continue
    mkdir -p "$work/plugin-$g/evals/$s"
    cp -R "$work/evals-$g/$s/$c" "$work/plugin-$g/evals/$s/$c"
  done <"$work/cases-$g"
  [[ -d "$work/plugin-$g/evals" ]] || return 0
  echo "skill-test: running each case under 2 of 3 runs 9 more times, and 12 times at the merge base" >&2
  more="$(claude_eval "$work/plugin-$g" 9)" || exit 2
  jq -s '.[1].cases as $more | .[0] | .cases |= map(.dir as $d | .arms.with += [$more[] | select(.dir == $d) | .arms.with[]])' \
    "$res/result.json" "$more/result.json" >"$res/all.json"
  mv "$res/all.json" "$res/result.json"
  b="$(default_branch "$root")"
  [[ -z "$b" ]] || mb="$(git -C "$root" merge-base "$b" HEAD 2>/dev/null)" || mb=""
  [[ -n "$mb" ]] || return 0
  [[ -n "$(git -C "$root" diff --name-only "$mb" -- . ':(exclude)evals' ":(exclude)$results"
    git -C "$root" ls-files --others --exclude-standard -- . ':(exclude)evals')" ]] || return 0
  mkdir -p "$work/tree-base"
  git -C "$root" archive "$mb" | tar -x -C "$work/tree-base"
  while IFS=$'\t' read -r s c _; do
    [[ -d "$work/plugin-$g/evals/$s/$c" && -n "$(skill_dir "$root" "$mb" "$s")" && -f "$work/tree-base/evals/$s.md" ]] || continue
    split_test "$work/tree-base/evals/$s.md" "$work/split-base/$s" persistent | cut -f1 | grep -qxF "$c" || continue
    mkdir -p "$work/base-$g/evals/$s"
    cp -R "$work/plugin-$g/evals/$s/$c" "$work/base-$g/evals/$s/$c"
  done <"$work/cases-$g"
  [[ -d "$work/base-$g" ]] || return 0
  build_copy "$work/base-$g" "$g" "$work/tree-base"
  more="$(claude_eval "$work/base-$g" 12)" || exit 2
  jq --arg commit "$(git -C "$root" rev-parse --short "$mb")" '. + {commit: $commit}' "$more/result.json" >"$res/base.json"
}

# record RESULT-DIR REF CASES: appends a result line for each case of the file CASES and prints its row. REF is
# head or base for a change test, empty for a persistent one. Sets last_passes to the passes of the last case.
record() {
  local res="$1" ref="$2" cases="$3" s c k p n cost secs h prev claude_v need verdict now base bp bn bcost
  claude_v="$(jq -r '.claudeVersion // "unknown" | split(" ")[0]' "$res/result.json")"
  now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  while IFS=$'\t' read -r s c k; do
    read -r p n cost secs < <(counts "$res/result.json" "evals/$s/$c")
    base=null bn=0
    if [[ -f "$res/base.json" ]]; then
      read -r bp bn bcost _ < <(counts "$res/base.json" "evals/$s/$c")
      if ((bn)); then
        base="$(jq -c --argjson p "$bp" --argjson n "$bn" '{passes: $p, runs: $n, commit}' "$res/base.json")"
        cost="$(jq -n "$cost + $bcost")"
      fi
    fi
    if [[ "$ref" == base ]]; then
      h="$base_hash"
    else
      h="$(hash_of "$root" - "$(skill_dir "$root" - "$s")" "${test_rel:-evals/$s.md}")"
    fi
    prev="$(latest "$log" '.skill == $s and .case == $c and .kind == $k and .model == $m and .effort == $e and (.ref // "") == $r' \
      --arg s "$s" --arg c "$c" --arg k "$k" --arg m "$model" --arg e "$effort" --arg r "$ref" | jq -r '"\(.passes)/\(.runs) on \(.date)"')"
    why_text=""
    [[ "$ref" == base ]] || why_text="$(why "$res/result.json" "evals/$s/$c")"
    jq -nc --arg date "$now" --arg kind "$k" --arg skill "$s" --arg case "$c" --arg change "$change_name" --arg ref "$ref" \
      --arg model "$model" --arg effort "$effort" --argjson passes "$p" --argjson runs "$n" --argjson cost "$cost" \
      --argjson secs "$secs" --argjson base "$base" --arg hash "$h" --arg commit "$commit" --arg claude "$claude_v" \
      --arg why "$why_text" '
      {date: $date, kind: $kind, skill: $skill, case: $case}
      + (if $kind == "change" then {change: $change, ref: $ref} else {} end)
      + {model: $model, effort: $effort, passes: $passes, runs: $runs} + (if $base then {base: $base} else {} end)
      + (if $why == "" then {} else {why: $why} end)
      + {cost: ($cost * 10000 | round / 10000),
         seconds: ($secs | round), hash: $hash, commit: $commit, claude: $claude}' >>"$log"
    last_passes="$p"
    if [[ -n "$change_file" ]]; then need=4; else need=$(((n * 2 + 2) / 3)); fi
    verdict=ok
    if ((p >= need)); then :
    elif ((bn)) && jq -en "$worse worse($p; $n; $bp; $bn) | not" >/dev/null; then verdict=same
    else verdict=FAIL; [[ "$ref" == base ]] || fails=$((fails + 1)); fi
    [[ "$ref" != base ]] || verdict=""
    total_cost="$(jq -n "$total_cost + $cost")"
    ((bn == 0)) || verdict="$verdict, $bp/$bn at base"
    printf '%-22s %-12s %-44s %s/%s %-4s %s\n' "$s" "$k${ref:+ $ref}" "$c" "$p" "$n" "$verdict" "${prev:+(before: $prev)}"
  done <"$cases"
}

# sort_log FILE: sorts the lines of FILE by skill, then by date, keeping each line's bytes and the order of
# ties. A day sorts before every time of that day, and a line that is not a result object sorts first.
sort_log() {
  local sorted
  sorted="$(mktemp "${TMPDIR:-/tmp}/skill-test.XXXXXX")"
  jq -nRr '[inputs | select(length > 0)] | to_entries
    | map(((try (.value | fromjson | objects) catch null) // {}) as $j
      | {k: [($j.skill // "" | tostring), ($j.date // "" | tostring), .key], v: .value})
    | sort_by(.k) | .[].v' "$1" >"$sorted" && cat "$sorted" >"$1"
  rm -f "$sorted"
}

printf '%-22s %-12s %-44s %s\n' skill kind case passes/runs
if [[ -z "$change_file" ]]; then
  for g in "${groups[@]}"; do
    [[ -s "$work/cases-$g" ]] || continue
    res="$(claude_eval "$work/plugin-$g")" || exit 2
    [[ "$confirm" == false ]] || rerun_failed "$g" "$res"
    record "$res" "" "$work/cases-$g"
  done
else
  g="${groups[0]}"
  res="$(claude_eval "$work/plugin-$g")" || exit 2
  record "$res" head "$work/cases-$g"
  if [[ "$change_kind" == fix ]]; then
    head_passes="$last_passes"
    s="${selected[0]}"
    b="$(default_branch "$root")"
    [[ -n "$b" ]] || die "a fix runs against the default branch of origin, and there is none"
    mb="$(git -C "$root" merge-base "$b" HEAD)" || die "no merge base with $b"
    bd="$(skill_dir "$root" "$mb" "$s")"
    [[ -n "$bd" ]] || die "$b has no skill $s for the fix to beat; make the test kind: feature"
    cd_now="$(skill_dir "$root" - "$s")"
    dest_of() { local p="$1"; [[ "$p" != .agents/skills/* ]] || p="skills/${p#.agents/skills/}"; printf '%s\n' "$p"; }
    # The base copy: the same copy, with the skill's own files as they are at the merge base.
    build_copy "$work/base" "$g"
    cp -R "$work/plugin-$g/evals" "$work/base/evals"
    skill_blobs "$root" - "$cd_now" | while read -r f _; do rm -f "$work/base/$(dest_of "$f")"; done
    skill_blobs "$root" "$mb" "$bd" | while read -r f blob; do
      mkdir -p "$(dirname "$work/base/$(dest_of "$f")")"
      git -C "$root" cat-file blob "$blob" >"$work/base/$(dest_of "$f")"
    done
    base_hash="$({ skill_blobs "$root" "$mb" "$bd"; skill_blobs "$root" - "$cd_now" "$test_rel" | grep -F "$test_rel "; } | hash_lines)"
    res="$(claude_eval "$work/base")" || exit 2
    record "$res" base "$work/cases-$g"
    if ((last_passes >= head_passes)); then
      echo "FAIL: the fix passes $head_passes of 6, not more than the base's $last_passes"
      fails=$((fails + 1))
    fi
  fi
fi
sort_log "$log"
printf 'model %s, effort %s, commit %s, cost $%.3f, results in %s\n' "$model" "$effort" "$commit" "$total_cost" "${log#"$root"/}"
((fails == 0))
