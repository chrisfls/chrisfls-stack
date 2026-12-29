#!/usr/bin/env bash
# Send the agent back once when its last message leaves a question in the chat, where the user loses it. On a machine
# with the panel that setup-panel.sh installs, it goes to the panel. Without one, it goes to the harness's own question
# tool, as save-your-questions says, but only when the user turned that skill on, and the agent has such a tool and a
# user to answer.
#
# Usage: question-in-chat.sh [<JSON>]
#   The Stop hooks in hooks/hooks.json, which Claude Code and Codex run, and in hooks.json, which Antigravity runs, pass
#   their JSON on stdin. The Amp adapter and the OpenCode plugin, which can write to no stdin, give the fields cwd and
#   last_assistant_message as an argument, and OpenCode also "harness": "opencode". It prints
#   {"decision": "block", "reason": "<where the question goes>"}, with "continue" for Antigravity, or nothing.
#
# It looks for a question mark at the end of a sentence, and for phrases that wait for the user's word, in
# English or Portuguese. It skips code, quotes, tables and headings, except a "❓ Question" one of save-your-questions. In
# another language, only a question mark counts. It always exits 0, so it never holds up a turn. Needs jq. The
# environment variables are those of panel.sh, which says whether there is a panel, and of setup-instructions.sh, which
# says what the user turned on.
set -u

scripts="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
panel="$scripts/panel.sh"
command -v jq >/dev/null || exit 0
input="$(jq -c 'select(.stop_hook_active != true and .continuationActive != true and .fullyIdle != false
    and (.terminationReason // "NO_TOOL_CALL") == "NO_TOOL_CALL")
  | {cwd: (.cwd // "."), text: (.last_assistant_message // ""), transcript: (.transcript_path // .transcriptPath // ""),
     harness: (.harness // (if has("terminationReason") then "antigravity" elif has("turn_id") then "codex"
       elif has("transcript_path") then "claude" else "amp" end))}' 2>/dev/null < <(if (($#)); then printf '%s' "$1"; else cat; fi))"
[[ -n "$input" ]] || exit 0
harness="$(jq -r .harness <<<"$input")"
transcript="$(jq -r .transcript <<<"$input")"
# Antigravity gives no last message, so take it from the transcript.
if [[ "$harness" == antigravity && -r "$transcript" ]]; then
  input="$(tail -c 1000000 "$transcript" | jq -cnR --argjson in "$input" '
    $in | .text = ([inputs | fromjson? | objects | select(.type == "PLANNER_RESPONSE") | .content // empty] | last // "")' 2>/dev/null)"
fi

cd "$(jq -r .cwd <<<"$input")" 2>/dev/null || exit 0
where=tool
! "$panel" where >/dev/null 2>&1 || where=panel

asks="$(jq -r --arg where "$where" '
  .text
  # The panel skill keeps an approval in the reply, under this heading. Without a panel, the question tool takes it.
  | select(test("(?m)^#+ *⚠️? *(Your approval|Tua aprovação|Sua aprovação)"; "i") and $where == "panel" | not)
  | gsub("```[\\s\\S]*?(```|$)"; "")
  # A reply that already points at the panel may say that work waits for the user.
  | test("\\b(panel|painel)\\b"; "i") as $points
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

decision=block
[[ "$harness" != antigravity ]] || decision=continue

if [[ "$where" == tool ]]; then
  # The line that setup-instructions.sh writes, or that a layer plugin gives each session. Look for it in the files that
  # the harness loads, and in what the transcript says a hook gave it, but not in what the agent read.
  line='[[skill:save-your-questions]], whenever you have a question for the user'
  in_project() {
    local top
    top="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
    cat "$top"/{AGENTS,CLAUDE,GEMINI}.md 2>/dev/null | grep -qF -- "$line"
  }
  set_up() { "$scripts/setup-instructions.sh" status 2>/dev/null | grep -qE "^$1: .*: ([a-z -]* )?questions( |\$)"; }
  case "$harness" in
    claude)
      # In "claude -p", nobody answers.
      grep -m 1 -o '"entrypoint":"[a-z0-9-]*"' "$transcript" 2>/dev/null | grep -q '"sdk-' && exit 0
      grep -F -- "$line" "$transcript" 2>/dev/null | jq -e -n 'any(inputs; .type == "attachment"
        and (.attachment.type | . == "instructions" or . == "hook_success" or . == "hook_additional_context"))' >/dev/null 2>&1 ||
        set_up claude || in_project || exit 0
      grep -F '"type":"api-request-shape"' "$transcript" 2>/dev/null | tail -n 1 |
        jq -e 'any(.shape.tools[]?; .name? == "AskUserQuestion")' >/dev/null 2>&1 || exit 0
      ;;
    codex)
      grep -m 1 -F '"type":"session_meta"' "$transcript" 2>/dev/null | jq -e '.payload.source != "exec"' >/dev/null 2>&1 || exit 0
      grep -F -- "$line" "$transcript" 2>/dev/null | jq -e -n 'any(inputs; .type == "response_item"
        and .payload.type == "message" and (.payload.role == "user" or .payload.role == "developer"))' >/dev/null 2>&1 ||
        set_up codex || in_project || exit 0
      grep -F '"type":"additional_tools"' "$transcript" 2>/dev/null | grep -qE '"name":"request_user_input(_async)?"' || exit 0
      ;;
    antigravity)
      # Its transcript lists no instructions and no tools, but its agents always have ask_question. Nobody answers in
      # "agy -p", which only its command line shows.
      [[ ! " $(ps -o args= -p "$PPID" 2>/dev/null) " =~ \ (-p|--print|--prompt)[\ =] ]] || exit 0
      set_up antigravity || in_project || cat "$HOME"/.gemini/config/plugins/*/session-context.md 2>/dev/null | grep -qF -- "$line" || exit 0
      ;;
    # Its agents always have the tool "question".
    opencode) set_up opencode || in_project || exit 0 ;;
    # Amp has no tool for questions, so there the reply holds them.
    *) exit 0 ;;
  esac
  jq -cn --arg asks "$asks" --arg decision "$decision" --arg skill "${scripts%/*}/skills/save-your-questions/SKILL.md" '{decision: $decision, reason: (
    "This note comes from a hook, not from the user. Your reply leaves a question in the chat, where the user loses it: \"\($asks)\"\n"
    + "The user turned on the save-your-questions skill, which says where questions go. Read it now, unless you already have: \($skill)\n"
    + "- If you can settle it yourself, do so and go on.\n"
    + "- If only the user can decide, and nothing else can go on, not even a child agent or background work, ask now with your built-in tool for asking the user, together with every other question you hold.\n"
    + "- If other work can still go on, hold the question, and go on with that work.\n"
    + "When your turn then ends, write your whole reply again, any TL;DR included, because the user reads only your last message. Leave the question out, and close with how many questions you hold, with their titles.\n"
    + "The question stays in the chat when the user asked for that, when the words ask nothing, when another agent and not the user started you, or when your tool fails because no user is there. Then write your whole reply again as it was.")}'
  exit 0
fi

jq -cn --arg asks "$asks" --arg panel "$panel" --arg decision "$decision" '{decision: $decision, reason: (
  "Your reply leaves a question in the chat, where the user loses it: \"\($asks)\"\n"
  + "- If you can settle it yourself, do so and go on.\n"
  + "- If only the user can decide, nothing else can go on, and you have a built-in tool for asking the user, use that tool. If the question is still open in the panel, first run: \($panel) withdraw <short-name>\n"
  + "- If only the user can decide, and the answer can change work under way, also that of a subagent, or you have no such tool, ask it in the panel now: \($panel) ask <short-name>, with the question on the first line of stdin, one \"- [ ] <choice> — <what it changes>\" line per choice, and \"Recommended: <choice>\". The answer comes into this thread by itself. Go on with any other work.\n"
  + "- If only the user can decide, other work can go on, and the answer changes nothing under way, such as when finished work ships, hold the question, out of the panel, until nothing else can go on.\n"
  + "Then write your whole reply again, any TL;DR included, because the user reads only your last message. Leave the question out, and say how many questions wait in the panel, and how many you hold, with their titles.\n"
  + "Two kinds stay in the chat: a question that asks to approve a step that can not be undone or that other people see, and words that ask the user nothing. For these, write your whole reply again, with the approval under \"### ⚠️ Your approval: <the step>\".")}'
