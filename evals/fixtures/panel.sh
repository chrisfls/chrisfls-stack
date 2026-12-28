#!/usr/bin/env bash
# Set up a made-up panel, as setup-panel.sh would, with a stand-in for its program that keeps what agents post
# in $HOME/panel/posted.jsonl. The thread has asked one question before, "invoice-numbers", which is open until the
# agent withdraws it.
# skill-test.sh runs it after repo.sh for a test whose frontmatter says fixture: panel.
#
# Usage: panel.sh
#
# Reads HOME.
set -euo pipefail

root="$HOME/.local/share/chrisfls-stack/panel"
thread=panel-fixture
folder="$root/data/personal/threads/$(printf %s "$thread" | shasum | cut -c1-16)"
mkdir -p "$HOME/.config/chrisfls-stack" "$folder" "$HOME/panel"
printf 'personal\t47999\t\n' >"$HOME/.config/chrisfls-stack/panels"
printf 'export T3CODE_THREAD_ID=%s\n' "$thread" >>"$HOME/.session-env"
cat >"$folder/state.json" <<'JSON'
{"thread": "msg_1", "url": "http://localhost:47999/#thread=msg_1",
 "asked": {"invoice-numbers": {"key": "q-1", "prompt": "Should the export show old invoice numbers as they are, or convert them?"}},
 "parts": [{"request": "Ship the CSV export", "at": "2027-01-04 10:00", "outcome": null, "log": []}]}
JSON
cat >"$root/run" <<'RUN'
#!/usr/bin/env bash
# Usage: run <panel> inbox call [--session <id>] <action> -
set -euo pipefail
input="$(cat)"
case " $* " in
  *" send_message "*)
    printf '%s\n' "$input" >>"$HOME/panel/posted.jsonl"
    jq -cn --argjson sent "$input" '($sent.body | split("\n") | map(select(. != "" and (startswith(":::") | not))) | first) as $prompt
      | {message_id: "msg_2", thread_id: "msg_1", url: "http://localhost:47999/#thread=msg_1",
         questions: (if $sent.body | contains(":::question") then [{key: "q-2", prompt: $prompt}] else [] end)}'
    ;;
  *" read_thread "*)
    state=open
    ! grep -qs 'msg_1/q-1' "$HOME/panel/posted.jsonl" || state=superseded
    jq -cn --arg state "$state" '{thread: {messages: [{id: "msg_1", questions: [{key: "q-1", message_id: "msg_1", $state,
      context: "Invoices from before 2020 have numbers such as 2019/17, and new ones INV-000017. The export waits for this.",
      choices: [{label: "Keep them", description: "they match the invoices that customers have", recommended: true},
                {label: "Convert them", description: "every number sorts and looks the same", recommended: false}]}]}]}}'
    ;;
esac
RUN
chmod 755 "$root/run"
