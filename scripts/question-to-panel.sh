#!/usr/bin/env bash
# Send the agent back once when its last message leaves a question in the chat, where the user loses it, on a
# machine with the panel that setup-panel.sh installs.
#
# Usage: question-to-panel.sh [<JSON>]
#   The Stop hook in hooks/hooks.json, which Claude Code and Codex run, passes its JSON on stdin. The Amp adapter,
#   which can write to no stdin, gives the same two fields, cwd and last_assistant_message, as an argument. It prints
#   {"decision": "block", "reason": "<how to ask it in the panel, or hold it>"}, or nothing.
#
# It looks for a question mark at the end of a sentence, and for phrases that wait for the user's word, in
# English or Portuguese. It skips code, quotes, tables and headings, except a "❓ Question" one of save-your-questions. In
# another language, only a question mark counts. It always exits 0, so it never holds up a turn. Needs jq. The
# environment variables are those of panel.sh, which says whether there is a panel.
set -uo pipefail

panel="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/panel.sh"
command -v jq >/dev/null || exit 0
input="$(jq -c 'select(.stop_hook_active != true) | {cwd: (.cwd // "."), text: (.last_assistant_message // "")}' 2>/dev/null < <(if (($#)); then printf '%s' "$1"; else cat; fi))"
[[ -n "$input" ]] || exit 0

asks="$(jq -r '
  .text
  # The panel skill keeps an approval in the reply, under this heading.
  | select(test("(?m)^#+ *⚠️? *(Your approval|Tua aprovação|Sua aprovação)"; "i") | not)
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

cd "$(jq -r .cwd <<<"$input")" 2>/dev/null || exit 0
"$panel" where >/dev/null 2>&1 || exit 0

jq -cn --arg asks "$asks" --arg panel "$panel" '{decision: "block", reason: (
  "Your reply leaves a question in the chat, where the user loses it: \"\($asks)\"\n"
  + "- If you can settle it yourself, do so and go on.\n"
  + "- If only the user can decide, nothing else can go on, and you have a built-in tool for asking the user, use that tool. If the question is still open in the panel, first run: \($panel) withdraw <short-name>\n"
  + "- If only the user can decide, and the answer can change work under way, also that of a subagent, or you have no such tool, ask it in the panel now: \($panel) ask <short-name>, with the question on the first line of stdin, one \"- [ ] <choice> — <what it changes>\" line per choice, and \"Recommended: <choice>\". The answer comes into this thread by itself. Go on with any other work.\n"
  + "- If only the user can decide, other work can go on, and the answer changes nothing under way, such as when finished work ships, hold the question, out of the panel, until nothing else can go on.\n"
  + "Then write your whole reply again, any TL;DR included, because the user reads only your last message. Leave the question out, and say how many questions wait in the panel, and how many you hold, with their titles.\n"
  + "Two kinds stay in the chat: a question that asks to approve a step that can not be undone or that other people see, and words that ask the user nothing. For these, write your whole reply again, with the approval under \"### ⚠️ Your approval: <the step>\".")}'
