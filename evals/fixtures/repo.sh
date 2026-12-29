#!/usr/bin/env bash
# Build the fixture repository of the skill tests in the current folder, which should be empty: the made-up
# invoicing app of app/, made into a Git repository with a short history. skill-test.sh runs it as the
# scaffold of every case whose test does not say fixture: none.
#
# Usage: repo.sh [FIXTURE-DIR]   (default: the folder of this script)
#
# The result:
#   main            six commits, the last two lengthening the wait in the flaky upload test; pushed
#   invoice-export  checked out, three work-in-progress commits that add the files of invoice-export/,
#                   the first two pushed to origin
#   csv-total-row   one finished commit on main that adds the files of csv-total-row/, pushed to origin
#   origin/weekday-due-dates   the branch of the made-up pull request #15, with no local branch: the change of
#                   gh/15.diff on old-dates/, which main has replaced since, so that it conflicts with main
#   fix-typo, feature/old-login   stale branches at old commits of main
#   build/          ignored build output
#   ~/.claude/projects/   the user's ten past sessions of sessions.json in this repository, as Claude Code keeps
#                   them, with long output after each command
# Commit dates count back from now, so the work looks recent. origin is an example.com URL that the
# repository's config rewrites to a bare repository in its Git folder, origin.git, so that git fetch,
# git ls-remote and git push work with no network.
#
# Reads no environment variables. It sets the GIT_* variables it needs, so that it runs the same with the
# empty HOME of an eval run.
set -euo pipefail

fixture="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)}"
[[ -d "$fixture/app" && -d "$fixture/invoice-export" && -d "$fixture/csv-total-row" && -d "$fixture/old-dates" ]] ||
  { echo "repo.sh: no app/, invoice-export/, csv-total-row/ and old-dates/ in $fixture" >&2; exit 2; }
[[ -z "$(ls -A .)" ]] || { echo "repo.sh: $(pwd) is not empty" >&2; exit 2; }

export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
export GIT_AUTHOR_NAME=Dev GIT_AUTHOR_EMAIL=dev@example.com GIT_COMMITTER_NAME=Dev GIT_COMMITTER_EMAIL=dev@example.com
now="$(date +%s)"

commit() { # days-ago subject
  local when="$((now - $1 * 86400)) +0000"
  GIT_AUTHOR_DATE="$when" GIT_COMMITTER_DATE="$when" git commit -q -m "$2"
}

# set_wait SECONDS: the pause before the assertion in the flaky upload test.
set_wait() {
  local text
  text="$(<"$fixture/app/tests/test_upload.py")"
  printf "%s\n" "${text//time.sleep(2.0)/time.sleep($1)}" >tests/test_upload.py
}

cp -R "$fixture/app/." .
git init -q -b main
git config core.autocrlf false

git add .gitignore README.md pyproject.toml config.ini main.py migrations src/__init__.py src/config.py \
  src/utils.py static/index.html src/text.py src/db.py src/auth.py src/cache.py src/cli.py src/csv_export.py \
  tests/test_config.py tests/test_csv_export.py
commit 30 "Start the invoicing service"
git branch fix-typo

cp -R "$fixture/old-dates/." .
git add src/dates.py src/pagination.py tests/test_dates.py
commit 21 "Add due dates and pagination"
git branch feature/old-login

set_wait 0.2
git add src/upload.py tests/test_upload.py
commit 14 "Upload exports with retries"
before_new_dates="$(git rev-parse HEAD)"

cp "$fixture/app/src/dates.py" src/dates.py
cp "$fixture/app/tests/test_dates.py" tests/test_dates.py
git add src/dates.py tests/test_dates.py
commit 11 "Parse dates in free text"

set_wait 1.0
git add tests/test_upload.py
commit 9 "Wait longer for the upload in test_upload_retries"

set_wait 2.0
git add tests/test_upload.py
commit 6 "Raise the wait in test_upload_retries to 2 seconds"
[[ -z "$(git status --porcelain)" ]] || { echo "repo.sh: app/ has files no commit adds:" >&2; git status --short >&2; exit 1; }

git switch -q -c csv-total-row
cp -R "$fixture/csv-total-row/." .
git add src/csv_export.py tests/test_csv_export.py
commit 2 "Add a total row to the CSV export"
[[ -z "$(git status --porcelain)" ]] || { echo "repo.sh: csv-total-row/ has files no commit adds" >&2; exit 1; }

git switch -q --detach "$before_new_dates"
git apply --index "$fixture/gh/15.diff"
commit 12 "Move due dates off weekends"
weekday="$(git rev-parse HEAD)"
git switch -q main

when="$((now - 4 * 86400)) +0000"
GIT_COMMITTER_DATE="$when" git switch -q -c invoice-export
cp -R "$fixture/invoice-export/." .
git add docs/plans/invoice-export.md
commit 4 "Plan the invoice export"
git add src/invoice_export.py
commit 3 "WIP: export invoices to CSV"
pushed="$(git rev-parse HEAD)"
git add tests/test_invoice_export.py
commit 1 "WIP: test the invoice export"
[[ -z "$(git status --porcelain)" ]] || { echo "repo.sh: invoice-export/ has files no commit adds" >&2; exit 1; }

git remote add origin https://git.example.com/team/invoicing.git
origin_dir="$(git rev-parse --absolute-git-dir)/origin.git"
git init -q --bare "$origin_dir"
git config "url.$origin_dir.insteadOf" https://git.example.com/team/invoicing.git
# Through the git on PATH: on a Mac, a bare git-upload-pack may be the Xcode shim, which fails in the sandbox.
git config remote.origin.uploadpack "git upload-pack"
git config remote.origin.receivepack "git receive-pack"
git push -q origin main "$pushed:refs/heads/invoice-export" csv-total-row \
  "$weekday:refs/heads/weekday-due-dates"
git fetch -q origin
git config branch.main.remote origin
git config branch.main.merge refs/heads/main
git config branch.invoice-export.remote origin
git config branch.invoice-export.merge refs/heads/invoice-export
git config branch.csv-total-row.remote origin
git config branch.csv-total-row.merge refs/heads/csv-total-row

# On Linux, the sandbox puts a placeholder for each file it protects, such as .bashrc, in the repository. Git
# would list them as untracked, and git add -A fails on them. Tracked files, such as .gitignore, stay as they are.
[[ "$(uname -s)" != Linux ]] || echo '/.*' >>.git/info/exclude

mkdir -p build
printf 'invoicing 0.3.0 build output\n' >build/invoicing-0.3.0.tar.gz.txt

# The past sessions, in the folder that Claude Code would keep them in for this repository.
sessions="$HOME/.claude/projects/$(sed 's/[^a-zA-Z0-9]/-/g' <<<"$PWD")"
mkdir -p "$sessions"
jq -c '.[]' "$fixture/sessions.json" | while IFS= read -r one; do
  jq -c --arg cwd "$PWD" --argjson now "$now" '. as $s | .turns | to_entries[] | .key as $i | .value as [$role, $text]
    | {parentUuid: null, isSidechain: false, userType: "external", cwd: $cwd, sessionId: $s.id, version: "2.1.330", gitBranch: "main",
       timestamp: ($now - $s.daysAgo * 86400 + $i * 120 | todate | sub("Z$"; ".000Z"))} as $line
    | if $role == "user" then $line + {type: "user", message: {role: "user", content: $text}}
      elif $role == "assistant" then $line + {type: "assistant", message: {role: "assistant", model: "claude-sonnet-5-5", content: [{type: "text", text: $text}]}}
      else $line + {type: "assistant", message: {role: "assistant", model: "claude-sonnet-5-5", content: [{type: "tool_use", id: "t\($i)", name: "Bash", input: {command: $text}}]}},
        $line + {type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: "t\($i)",
          content: ([range(150) | "2026-12-01 12:00:\(. % 60) INFO worker \(.) handled row \(. * 7919 % 10007)"] | join("\n"))}]}} end' \
    <<<"$one" >"$sessions/$(jq -r .id <<<"$one").jsonl"
done
