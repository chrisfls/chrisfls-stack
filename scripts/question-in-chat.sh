#!/usr/bin/env bash
# Send the agent back once when its last message leaves a question in the chat, where the user loses it. The question
# goes to the harness's own question tool, or aside, as save-your-questions says. It does so only when the user turned
# that skill on, and the agent has such a tool and a user to answer. The Amp adapter does not run it yet.
#
# Usage: question-in-chat.sh [<JSON>]
#   The Stop hooks in hooks/hooks.json, which Claude Code and Codex run, and in hooks.json, which Antigravity runs, pass
#   their JSON on stdin. The OpenCode plugin, which can write to no stdin, gives the fields cwd, last_assistant_message,
#   user_messages and "harness": "opencode" as an argument. It prints {"decision": "block", "reason": "<where the
#   question goes>"}, with "continue" for Antigravity, or nothing.
#
# It skips the questions thread, which the messages that agents send it show, because its questions belong there.
# It looks for a question mark at the end of a sentence, and for phrases that wait for the user's word, in
# English or Portuguese. It skips code, quotes, tables and headings, except a "❓ Question" one of save-your-questions. In
# another language, only a question mark counts. It always exits 0, so it never holds up a turn. Needs jq. The
# environment variables are those of setup-instructions.sh, which says what the user turned on.
set -u

scripts="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
command -v jq >/dev/null || exit 0
input="$(jq -c 'select(.stop_hook_active != true and .continuationActive != true and .fullyIdle != false
    and (.terminationReason // "NO_TOOL_CALL") == "NO_TOOL_CALL")
  | {cwd: (.cwd // "."), text: (.last_assistant_message // ""), transcript: (.transcript_path // .transcriptPath // ""),
     user_messages: (.user_messages // []), harness: (.harness // (if has("terminationReason") then "antigravity" elif has("turn_id") then "codex"
       else "claude" end))}' 2>/dev/null < <(if (($#)); then printf '%s' "$1"; else cat; fi))"
[[ -n "$input" ]] || exit 0
harness="$(jq -r .harness <<<"$input")"
transcript="$(jq -r .transcript <<<"$input")"
# Antigravity gives no last message, so take it from the transcript.
if [[ "$harness" == antigravity && -r "$transcript" ]]; then
  input="$(tail -c 1000000 "$transcript" | jq -cnR --argjson in "$input" '
    $in | .text = ([inputs | fromjson? | objects | select(.type == "PLANNER_RESPONSE") | .content // empty] | last // "")' 2>/dev/null)"
fi

cd "$(jq -r .cwd <<<"$input")" 2>/dev/null || exit 0

asks="$(jq -r '
  .text
  | gsub("```[\\s\\S]*?(```|$)"; "")
  # A reply that already points at the questions thread or file may say that work waits for the user.
  | test("\\b(questions (thread|file)|questions\\.md|(thread|arquivo) de perguntas)\\b"; "i") as $points
  | gsub("`[^`\n]*`"; "")
  | [match("(?m)^#+ *❓[^\n]*"; "g").string | sub("^#+ *"; "")] as $titles
  | gsub("(?m)^[ \t]*[>#|][^\n]*"; "")
  | gsub("\"[^\"\n]*\"|“[^”\n]*”"; "")
  | [ $titles[], match("[^.!?\n]*\\?(?=[\\s*_)]|$)"; "g").string,
      (select($points | not) | match("[^.!?\n]*\\b((reply|answer) with (1|a)\\b|until you (tell|say|answer|choose|pick|decide|confirm)|once you (tell|answer|choose|pick|decide|confirm)|tell me (which|what|whether|if|the)|let me know (which|what|whether|if)|I (still )?need you to|I (still )?need your (answer|choice|decision|ok|approval)|me (diz|diga|fala|avisa) (se|qual|quais|o que|quando)|preciso que (tu|você)|preciso d[aeo] (tua|sua|teu|seu))\\b[^.!?\n]*"; "gi").string
        | select(test("\\b(will|would|can|could|to) tell me"; "i") | not)) ]
  | map(gsub("^[\\s*_-]+|[\\s*_]+$"; "")) | map(select(length > 3)) | first // empty | .[:200]
' <<<"$input" 2>/dev/null)"
[[ -n "$asks" ]] || exit 0

# The messages that questions-thread.md, of the save-your-questions skill, has agents send the questions thread.
# scripts/keep-going.sh looks for the same ones. Only messages count, not what the agent read, such as that file.
{ jq -c '{user_messages}' <<<"$input"; [[ ! -r "$transcript" ]] || cat "$transcript"; } | jq -e -nR '
  def text: if type == "string" then . else .[]? | select(.type == "text" or .type == "input_text") | .text end;
  any(inputs | fromjson? | objects
    | if .user_messages then .user_messages[]
      elif .type == "user" and .isMeta != true and .isSidechain != true then .message.content | text
      elif .type == "event_msg" and .payload.item.type? == "UserMessage" then .payload.item.content | text
      elif .type == "USER_INPUT" then .content // "" | sub("^\\s*<USER_REQUEST>\\s*"; "")
      else empty end;
    test("(?m)^(You are the user.s questions thread|Another agent (has|drops) .{1,20} for the user)\\b"))' >/dev/null 2>&1 && exit 0

decision=block
[[ "$harness" != antigravity ]] || decision=continue

# The line that setup-instructions.sh writes, or that a layer plugin gives each session. Look for it in the files that
# the harness loads, and in what the transcript says a hook gave it, but not in what the agent read.
line='<!-- Begin chrisfls-stack setup: ([a-z]+ )*questions[ .]'
in_project() {
  local top
  top="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
  cat "$top"/{AGENTS,CLAUDE,GEMINI}.md 2>/dev/null | grep -qE -- "$line"
}
set_up() { "$scripts/setup-instructions.sh" status 2>/dev/null | grep -qE "^$1: .*: ([a-z -]* )?questions( |\$)"; }
case "$harness" in
  claude)
    # In "claude -p", nobody answers.
    grep -m 1 -o '"entrypoint":"[a-z0-9-]*"' "$transcript" 2>/dev/null | grep -q '"sdk-' && exit 0
    grep -E -- "$line" "$transcript" 2>/dev/null | jq -e -n 'any(inputs; .type == "attachment"
      and (.attachment.type | . == "instructions" or . == "hook_success" or . == "hook_additional_context"))' >/dev/null 2>&1 ||
      set_up claude || in_project || exit 0
    grep -F '"type":"api-request-shape"' "$transcript" 2>/dev/null | tail -n 1 |
      jq -e 'any(.shape.tools[]?; .name? == "AskUserQuestion")' >/dev/null 2>&1 || exit 0
    ;;
  codex)
    grep -m 1 -F '"type":"session_meta"' "$transcript" 2>/dev/null | jq -e '.payload.source != "exec"' >/dev/null 2>&1 || exit 0
    grep -E -- "$line" "$transcript" 2>/dev/null | jq -e -n 'any(inputs; .type == "response_item"
      and .payload.type == "message" and (.payload.role == "user" or .payload.role == "developer"))' >/dev/null 2>&1 ||
      set_up codex || in_project || exit 0
    grep -F '"type":"additional_tools"' "$transcript" 2>/dev/null | grep -qE '"name":"request_user_input(_async)?"' || exit 0
    ;;
  antigravity)
    # Its transcript lists no instructions and no tools, but its agents always have ask_question. Nobody answers in
    # "agy -p", which only its command line shows.
    [[ ! " $(ps -o args= -p "$PPID" 2>/dev/null) " =~ \ (-p|--print|--prompt)[\ =] ]] || exit 0
    set_up antigravity || in_project || cat "$HOME"/.gemini/config/plugins/*/session-context.md 2>/dev/null | grep -qE -- "$line" || exit 0
    ;;
  # Its agents always have the tool "question".
  opencode) set_up opencode || in_project || exit 0 ;;
  *) exit 0 ;;
esac
jq -cn --arg asks "$asks" --arg decision "$decision" --arg skill "${scripts%/*}/skills/save-your-questions/SKILL.md" '{decision: $decision, reason: (
  "This note comes from a hook, not from the user. Your reply leaves a question in the chat, where the user loses it: \"\($asks)\"\n"
  + "The user turned on the save-your-questions skill, which says where questions go. Read it now, unless you already have: \($skill)\n"
  + "- Unless the user turned autonomous mode on, never decide for them: not what your reply offered them, such as which of your findings to fix, and nothing else that shapes the product or the whole task, such as its scope, what to build or how it behaves. That holds even when a memory or you recommend an option: a general wish to follow your recommendation does not cover this question. Ask, and do none of it yet.\n"
  + "- If the user turned autonomous mode on, ask them nothing: decide as that skill says, and go on.\n"
  + "- If the user\u0027s words, a rule or the design already answer this exact question, take that option, say so, and go on.\n"
  + "- If only the user can decide, and nothing else can go on, not even a child agent or background work, ask now with your built-in tool for asking the user, together with every other open question.\n"
  + "- If other work can still go on, or a background job still runs, open no question tool. Put the question aside now, as the skill says, and go on.\n"
  + "When your turn then ends, write your whole reply again, any TL;DR included, because the user reads only your last message. Leave the question out, and close with only how many questions wait aside, and where.\n"
  + "The question stays in the chat when the user asked for that, when the words ask nothing, when another agent and not the user started you, or when your tool fails because no user is there. Then write your whole reply again as it was.")}'
