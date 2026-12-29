#!/usr/bin/env bash
# Test what this plugin does in each harness, with a stand-in for the model (see stand-in-model.py), so that a
# run costs nothing, needs no sign-in and gives the same result each time. It runs the harness itself, with the
# plugin installed from this checkout, in a temporary home folder, so that the user's own setup stays as it is.
#
# Usage: harness-test.sh [claude|codex|antigravity|opencode]...
#   Tests the named harnesses, or each one on PATH, all at the same time. Prints one line per check, "ok" or
#   "FAIL", and a "skip" line for each harness that is not on PATH. Exits 1 when a check fails, or when no
#   harness ran.
#
# Checks, in each harness:
#   context      the first request of a session holds the project's AGENTS.md, the plugin's session note with the
#                meaning of [[skill:<name>]], every listed skill and no hidden one, and the text that
#                setup-instructions.sh writes into the harness's own file
#   keep-going   with Keep going on, a turn that ends on an offer goes on, with the hook's note, to a second
#                answer, and with it off the offer ends the turn
#   question     in Claude Code, run as an app whose user can answer, and in OpenCode, a question left in the chat sends the
#                agent back to its question tool, and in Claude Code without a user it does not
#   refused      in Claude Code only, a hidden skill that the Skill tool refuses gets the path of its file
# What only a real model can show, such as whether a skill triggers, stays with skill-test.sh.
#
# Amp is not here, because its model is called from Amp's servers. OpenCode is version 2, from the npm package
# @opencode/cli, whose command is opencode2.
#
# Needs jq, git, python3 and perl. Environment variables it reads: PATH, and TMPDIR, where the temporary folders go
# (default /tmp).
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
work="$(mktemp -d "${TMPDIR:-/tmp}/harness-test.XXXXXX")"
work="$(cd "$work" && pwd -P)"
cleanup() {
  local servers
  servers="$(cat "$work"/*/server 2>/dev/null)" || true
  [[ -z "$servers" ]] || kill $servers 2>/dev/null || true
  # Antigravity writes to its home folder for a moment after it exits, which brings a deleted folder back.
  rm -rf "$work" || true
  sleep 1
  rm -rf "$work"
}
trap cleanup EXIT

offer='Fixed. Want me to commit it?'
rules() { # The judge of Keep going, the agent after its note, and the agent's first answer.
  jq -cn '{when: "You read the end of a coding agent.s turn", text: ({quote: "Want me to commit it?", asks: true} | tojson)}'
  jq -cn '{when: "This note comes from the Keep going hook", text: "Committed it."}'
  [[ "$1" != question ]] || jq -cn '{when: "This note comes from a hook", text: "Asked it. No question is left."}'
  [[ "$1" != refused ]] || jq -cn '{when: "due to disable-model-invocation", text: "Read it."},
    {when: "Fix the flaky test", tool: "Skill", input: {skill: "chrisfls-stack:unslop"}}'
  jq -cn --arg text "$offer" '{when: "Fix the flaky test", text: $text}'
}

# run HARNESS CHECK [NAME=VALUE...]: runs one turn in a new home folder and project, against a stand-in of its
# own. Leaves the requests in $dir/requests, and what the harness printed in $dir/out.
run() {
  local harness="$1" check="$2" port url
  shift 2
  dir="$work/$harness-$check"
  mkdir -p "$dir/requests" "$dir/home" "$dir/project" "$dir/bin"
  git -C "$dir/project" init -q
  echo 'Canary rule: when asked which canaries you know, answer canary-project.' >"$dir/project/AGENTS.md"
  echo '@AGENTS.md' >"$dir/project/CLAUDE.md"
  rules "$check" >"$dir/rules"
  # The text of setup-stack goes where the script puts it, into a file the harness must then load.
  case "$harness" in
    claude) mkdir -p "$dir/home/.claude" ;;
    codex) mkdir -p "$dir/home/.codex" ;;
    antigravity) mkdir -p "$dir/home/.gemini" ;;
    opencode) mkdir -p "$dir/home/.config/opencode" ;;
  esac
  env -i PATH="$PATH" HOME="$dir/home" TMPDIR="$dir" "$root/scripts/setup-instructions.sh" write "$harness" recommended >/dev/null
  python3 -I "$root/scripts/stand-in-model.py" "$dir/requests" "$dir/rules" 2>"$dir/server-errors" &
  echo $! >"$dir/server"
  for _ in $(seq 100); do [[ ! -s "$dir/requests/port" ]] || break; sleep 0.1; done
  port="$(cat "$dir/requests/port")" url="http://127.0.0.1:$port"
  # Only these variables, so that nothing of the session that runs this test reaches the harness. The keys are
  # made up. perl stops a harness that hangs, because macOS has no timeout command.
  local clean=(env -i PATH="$dir/bin:$PATH" HOME="$dir/home" TMPDIR="$dir" TERM=dumb CHRISFLS_STACK_KEEP_GOING=off "$@")
  local limit=(perl -e 'alarm shift; exec @ARGV' 60)
  # As an app with a user runs Claude Code, which then has its question tool.
  local user=(--output-format text) prompt="Fix the flaky test."
  if [[ "$harness" == claude && "$check" == question ]]; then
    user=(--input-format stream-json --output-format stream-json --verbose --permission-prompt-tool stdio)
    prompt='{"type":"user","message":{"role":"user","content":"Fix the flaky test."}}'
  fi
  (
    cd "$dir/project"
    case "$harness" in
      claude)
        "${clean[@]}" ANTHROPIC_BASE_URL="$url" ANTHROPIC_API_KEY=stand-in CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 \
          "${limit[@]}" claude -p --model haiku --plugin-dir "$root" "${user[@]}" <<<"$prompt"
        ;;
      codex)
        # Keep going starts its judge with --ignore-user-config, so the stand-in is named on each command line.
        printf '#!/bin/sh\n[ "$1" = exec ] || exec "%s" "$@"\nshift\nexec "%s" exec %s "$@"\n' "$(command -v codex)" "$(command -v codex)" \
          "-c model_provider=stand-in -c 'model_providers.stand-in={name=\"stand-in\",base_url=\"$url/v1\",wire_api=\"responses\",request_max_retries=0,stream_max_retries=0}'" >"$dir/bin/codex"
        chmod +x "$dir/bin/codex"
        "${clean[@]}" codex plugin marketplace add "$root"
        "${clean[@]}" codex plugin add chrisfls-stack@chrisfls-stack
        "${clean[@]}" "${limit[@]}" codex exec --skip-git-repo-check --dangerously-bypass-hook-trust -m gpt-6-luna "Fix the flaky test."
        ;;
      antigravity)
        mkdir -p "$dir/home/.gemini/antigravity-cli"
        echo '{"modelProvider": "gemini"}' >"$dir/home/.gemini/antigravity-cli/settings.json"
        clean+=(GEMINI_API_KEY=stand-in GOOGLE_GEMINI_BASE_URL="$url")
        "${clean[@]}" agy plugin install "$root"
        "${clean[@]}" "${limit[@]}" agy --no-server -p "Fix the flaky test."
        ;;
      opencode)
        mkdir -p "$dir/home/.config/opencode"
        jq -n --arg root "$root" --arg url "$url/v1" '{
          providers: {"stand-in": {package: "@opencode/ai/providers/openai-compatible", settings: {baseURL: $url, apiKey: "stand-in"}, models: {model: {}}}},
          model: "stand-in/model", skills: ["\($root)/skills"], plugins: ["\($root)/opencode/keep-going"],
          instructions: ["\($root)/opencode/hidden-skills.md", "\($root)/session-context.md"]}' >"$dir/home/.config/opencode/opencode.jsonc"
        "${clean[@]}" "${limit[@]}" opencode2 run --standalone "Fix the flaky test."
        ;;
    esac
  ) </dev/null >"$dir/out" 2>&1 || echo "exit $?" >>"$dir/out"
  # The text of each request, without its JSON escapes.
  for port in "$dir"/requests/request-*.json; do
    [[ ! -f "$port" ]] || jq -r '.. | strings' "$port" >"${port%.json}.txt"
  done
}

result() { # HARNESS CHECK PROBLEM...
  local harness="$1" check="$2"
  shift 2
  if (($# == 0)); then
    echo "ok    $harness $check"
    return
  fi
  printf "FAIL  $harness $check: %s\n" "$@"
  echo "      it printed: $(tail -n 3 "$work/$harness-$check/out" | tr '\n' ' ' | cut -c1-300)"
}

has() { grep -qF -- "$1" "$dir"/requests/request-*.txt 2>/dev/null; }

test_harness() {
  local harness="$1" name visibility problems=()
  run "$harness" context
  has 'answer canary-project' || problems+=("the project's AGENTS.md did not arrive")
  has '`[[skill:<name>]]` in a skill' || problems+=("the meaning of [[skill:<name>]] did not arrive")
  has "$(head -n 1 "$root/session-context.md")" || problems+=("session-context.md did not arrive")
  has 'whenever you write the last message of a turn' || problems+=("the text of setup-instructions.sh did not arrive")
  while IFS=$'\t' read -r name visibility _; do
    # Claude Code and Codex: "- <plugin>:<name>: ", Antigravity: "- <name> (<path>)", OpenCode: "<id><name></id>".
    if grep -qE "^ *(- (chrisfls-stack:)?$name(:| \()|<id>$name</id>)" "$dir"/requests/request-*.txt 2>/dev/null; then
      [[ "$visibility" == listed ]] || problems+=("the hidden skill $name is in the skills list")
    else
      [[ "$visibility" == hidden ]] || problems+=("the listed skill $name is not in the skills list")
    fi
  done < <("$root/scripts/skills.sh")
  has 'You read the end of a coding agent' && problems+=("Keep going is off, but its judge ran")
  has 'This note comes from the Keep going hook' && problems+=("Keep going is off, but the agent got its note")
  # Nobody answers in these runs. OpenCode does not say so.
  [[ "$harness" == opencode ]] || ! has 'This note comes from a hook' || problems+=("no user is there, but the agent was sent to its question tool")
  grep -qF "$offer" "$dir/out" || problems+=("the model's answer did not reach the user")
  result "$harness" context ${problems[@]+"${problems[@]}"}

  problems=()
  run "$harness" keep-going CHRISFLS_STACK_KEEP_GOING=low
  has 'You read the end of a coding agent' || problems+=("the judge did not run")
  has 'This note comes from the Keep going hook' || problems+=("the agent did not get the note")
  grep -qF 'Committed it.' "$dir/out" || problems+=("the agent's second answer did not reach the user")
  result "$harness" keep-going ${problems[@]+"${problems[@]}"}

  [[ "$harness" == claude || "$harness" == opencode ]] || return 0
  problems=()
  run "$harness" question CLAUDE_CODE_ENTRYPOINT=an-app
  has 'This note comes from a hook, not from the user. Your reply leaves a question' || problems+=("the agent did not get the note")
  grep -qF 'Asked it. No question is left.' "$dir/out" || problems+=("the agent's second answer did not reach the user")
  result "$harness" question ${problems[@]+"${problems[@]}"}

  [[ "$harness" == claude ]] || return 0
  problems=()
  run claude refused
  has 'due to disable-model-invocation' || problems+=("the Skill tool did not refuse a hidden skill")
  has "read $root/skills/unslop/SKILL.md" || problems+=("the agent did not get the path of the skill it was refused")
  result claude refused ${problems[@]+"${problems[@]}"}
}

harnesses=("$@")
((${#harnesses[@]})) || harnesses=(claude codex antigravity opencode)
running=()
for harness in "${harnesses[@]}"; do
  case "$harness" in
    claude | codex) command="$harness" ;;
    antigravity) command=agy ;;
    opencode) command=opencode2 ;;
    *) echo "harness-test: no harness named $harness; it takes claude, codex, antigravity and opencode" >&2; exit 2 ;;
  esac
  if command -v "$command" >/dev/null; then
    (trap - EXIT; test_harness "$harness") >"$work/$harness.result" 2>&1 &
    running+=("$harness" "$!")
  else
    echo "skip  $harness: $command is not on PATH"
  fi
done
((${#running[@]})) || { echo "harness-test: no harness to test" >&2; exit 1; }
status=0
for ((i = 0; i < ${#running[@]}; i += 2)); do
  wait "${running[i + 1]}" || { echo "FAIL  ${running[i]}: the test itself stopped"; status=1; }
  cat "$work/${running[i]}.result"
  ! grep -q '^FAIL' "$work/${running[i]}.result" || status=1
done
exit "$status"
