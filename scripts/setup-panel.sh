#!/usr/bin/env bash
# Install, on a Mac, the panel where agents ask questions and report results: Plannotator Inbox
# (https://github.com/backnotprop/plannotator), in one fixed version. Or connect this computer, a Mac or Linux, to
# a panel that runs on another computer. scripts/panel.sh talks to both.
#
# Usage: setup-panel.sh install <name>[@<address>][=<pattern>]...
#   Makes each panel, with its own data and address, and keeps it running. A project belongs to the first
#   panel whose pattern, an extended regular expression, matches one of its Git remotes, and otherwise to the
#   one without a pattern. Run it again to add a panel or change one.
#   A panel opens only on this computer. With an address, a name or IP of this computer on a private network
#   such as a VPN, it opens there too, without a password: whoever reaches the address can read and answer.
#   Example: setup-panel.sh install 'work@mac.vpn.example=github.com[:/]acme/' personal
# Usage: setup-panel.sh connect <name>@<URL>[=<pattern>]...
#   Uses a panel that runs on another computer, such as a Mac where it was installed with an address. This computer
#   gets a key of its own, and a small job that brings your replies into its T3 Code and Amp threads. Patterns work as
#   above.
#   Example: setup-panel.sh connect 'work@http://mac.vpn.example:47201=github.com[:/]acme/'
# Usage: setup-panel.sh cloud <name> [--relay <address>] <command>...
#   Lets agents on cloud machines, such as Amp orbs, reach the panel through a relay, end-to-end encrypted: that of
#   its maker, or the one at <address>, which starts with https://. It makes a key, and gives <command> one line on
#   stdin: the value of the secret CHRISFLS_STACK_PANEL for those machines. Whoever has it can read and write in the
#   whole panel. Run it again for a new key or another relay, which ends the old key.
#   For a panel that this computer connects to, it uses no relay: the machines call the panel's address, which starts
#   with https://. Its web server must let them reach /api/inbox/agent/call, the one path that asks for the key, and
#   nothing else. This computer wakes their Amp threads with the replies, with no Amp login, so run it on one that is
#   always on, such as the server itself. Only <command> writes to stdout there, so "cat" can pass the line on.
#   Example: setup-panel.sh cloud work amp secrets set --user --secret --data-file - CHRISFLS_STACK_PANEL
# Usage: setup-panel.sh cloud <name> off
#   Ends the key, and keeps a panel on this Mac off the relay again.
# Usage: setup-panel.sh status
# Usage: setup-panel.sh remove [<name>]...
#   Stops and removes these panels, or every panel, and leaves their data, whose folder it prints. One on another
#   computer goes on, without this computer's key.
#
# The panel's normal first start edits the settings of other agent programs and contacts its maker. The "run"
# file that this script writes switches all of that off, gives the panel a home folder of its own, and is the
# only way the panel starts, so the switches hold for every call.
#
# To update the panel: read what changed, then change the version and the hashes below. The hashes are those
# of the release's plannotator-darwin-*.tar.xz and plannotator-linux-* files.
#
# panel.sh runs "setup-panel.sh program" on a cloud machine: it downloads the program once, and prints its path.
#
# On a Mac with Amp, a job runs "panel.sh watch", from a copy that stays when the plugin's folder changes, so that a
# reply in a panel wakes the Amp thread that asked.
#
# Environment variables it reads:
#   CHRISFLS_STACK_CONFIG_ROOT, or else XDG_CONFIG_HOME: where the "panels" file is, in chrisfls-stack/ under
#     the second, which defaults to ~/.config.
#   XDG_DATA_HOME: where the program and the panels' data are, in chrisfls-stack/panel/. Default ~/.local/share.
#   CHRISFLS_STACK_PANEL_ARCHIVE: a downloaded archive to install in place of a download.
set -euo pipefail

version=0.29.57
case "$(uname)-$(uname -m)" in
  Darwin-arm64) file=plannotator-darwin-arm64.tar.xz hash=4e464e53efb84f9ad825914d364757df7fd66e1ebfc711dae11f1c2160cc5e4e ;;
  Darwin-*) file=plannotator-darwin-x64.tar.xz hash=49f4433b1c7cd500c2a0dabb358dabf50f02c2b1374c95842c1a9d21d1980096 ;;
  *-aarch64) file=plannotator-linux-arm64 hash=7d97b47491d37ef8d710b3bfa56a4f4576d25c2107a93bccb0a9a8814117df6b ;;
  *) file=plannotator-linux-x64 hash=37bfa4817ad16262825a56f64e38c128b5ed42b5e3f9be9c64b67ebc298c7720 ;;
esac

root="${XDG_DATA_HOME:-$HOME/.local/share}/chrisfls-stack/panel"
config="${CHRISFLS_STACK_CONFIG_ROOT:-${XDG_CONFIG_HOME:-$HOME/.config}/chrisfls-stack}"
panels="$config/panels"
agents="$HOME/Library/LaunchAgents"
domain="gui/$(id -u)"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
watch=chrisfls-stack.panel-watch

usage() { sed -n '6,34s/^# \{0,1\}//p' "${BASH_SOURCE[0]}" >&2; exit 2; }
fail() { echo "setup-panel: $*" >&2; exit 1; }
label() { printf 'chrisfls-stack.panel.%s' "${1:?a panel name}"; }
url() { [[ "$1" == - ]] && printf 'http://localhost:%s/' "$2" || printf 'http://%s:%s/' "$1" "$2"; } # address, port
answers() { curl -fs -m 2 -o /dev/null "http://127.0.0.1:$1/"; }

stop_job() { # label
  launchctl bootout "$domain/${1:?}" 2>/dev/null || true
  # bootout returns before the job is gone, and a bootstrap in between fails.
  for _ in $(seq 50); do launchctl print "$domain/${1:?}" >/dev/null 2>&1 || break; sleep 0.2; done
  ! launchctl print "$domain/${1:?}" >/dev/null 2>&1 || fail "$1 does not stop"
  rm -f "$agents/${1:?}.plist"
}
forget() { # name
  stop_job "$(label "$1")"
  stop_job "$(label "$1").address"
}
elsewhere() { awk -F '\t' -v name="$1" '$1 == name && $2 == "-" { print $3 }' "$panels" 2>/dev/null || true; } # name: its URL

download() {
  local program="$root/bin/plannotator-$version" folder archive
  [[ ! -x "$program" ]] || return 0
  folder="$(mktemp -d)"
  archive="${CHRISFLS_STACK_PANEL_ARCHIVE:-$folder/panel.tar.xz}"
  [[ -f "$archive" ]] || curl -fsSL -o "$archive" \
    "https://github.com/backnotprop/plannotator/releases/download/v$version/$file"
  if [[ "$(shasum -a 256 "$archive" | cut -d' ' -f1)" != "$hash" ]]; then
    rm -rf "$folder"
    fail "the download is not the version this script was checked with, so nothing was installed"
  fi
  mkdir "$folder/out"
  if [[ "$file" == *.tar.xz ]]; then tar -xf "$archive" -C "$folder/out"; else cp "$archive" "$folder/out/plannotator"; fi
  mkdir -p "$root/bin"
  chmod 755 "$(find "$folder/out" -type f -name 'plannotator*' -size +10M | head -n 1)"
  # In one step, because two agents on a cloud machine may both download it.
  mv -f "$(find "$folder/out" -type f -name 'plannotator*' -size +10M | head -n 1)" "$program"
  rm -rf "$folder"
}

# The one place that knows how the panel starts.
write_run() {
  local path="" tool
  # The panel wakes an agent through that agent's own command.
  for tool in t3 codex; do
    ! command -v "$tool" >/dev/null || path+="$(dirname "$(command -v "$tool")"):"
  done
  mkdir -p "$root/home"
  cat >"$root/run" <<RUN
#!/bin/sh
# Written by setup-panel.sh. Usage: run <panel> <the panel program's arguments>
root='$root'
panel="\${1:?a panel name}"
shift
port="\$(awk -F '\t' -v panel="\$panel" '\$1 == panel { print \$2 }' '$panels')"
[ -n "\$port" ] || { echo "run: no panel is named \$panel" >&2; exit 2; }
address="\$(awk -F '\t' -v panel="\$panel" '\$1 == panel && \$3 != "-" { print \$3 }' '$panels')"
[ -z "\$address" ] || export PLANNOTATOR_INBOX_PUBLIC_URL="http://\$address:\$port/"
export PLANNOTATOR_DATA_DIR="\$root/data/\$panel" PLANNOTATOR_INBOX_PORT="\$port"
export T3CODE_HOME="\${T3CODE_HOME:-$HOME/.t3}" CODEX_HOME="\${CODEX_HOME:-$HOME/.codex}" HOME="\$root/home"
export PATH="$path\$PATH"
# The panel needs no key or token, and starts the installed agents to list their models.
for name in \$(env | awk -F= '/^[A-Za-z_][A-Za-z0-9_]*(TOKEN|KEY|SECRET|PASSWORD)[A-Za-z0-9_]*=/ { print \$1 }'); do unset "\$name"; done
# Change no other program, add no instructions to agents, contact nobody, stay on this computer. Only a panel with a key
# for cloud machines uses a relay.
export PLANNOTATOR_RELAY_URL="\$(cut -f1 "\$root/data/\$panel/cloud" 2>/dev/null || echo off)"
export PLANNOTATOR_INBOX_CONNECT=0 PLANNOTATOR_INBOX_NOTES=0 PLANNOTATOR_INBOX_TAILSCALE=0
export NO_ANON_PING=1 PLANNOTATOR_LAUNCH_URL=off PLANNOTATOR_UPDATE_CHECK=0 PLANNOTATOR_AUTO_UPDATE=0
exec '$root/bin/plannotator-$version' "\$@"
RUN
  chmod 755 "$root/run"
}

free_port() {
  local port=47201
  while { [[ ! -f "$panels" ]] || cut -f2 "$panels"; } 2>/dev/null | grep -qx "$port" || nc -z 127.0.0.1 "$port" 2>/dev/null; do
    port=$((port + 1))
  done
  echo "$port"
}

# A line per panel: name, port, address or "-", pattern. The one without a pattern goes last, because it takes
# the rest.
write_panel() { # name, address, pattern, port or "-" for one on another computer
  local port="${4:-}" rest=""
  [[ ! -f "$panels" ]] || rest="$(awk -F '\t' -v name="$1" '$1 != name' "$panels")"
  if [[ -z "$3" && -n "$rest" ]] && awk -F '\t' '$4 == "" { found = 1 } END { exit !found }' <<<"$rest"; then
    fail "only one panel can go without a pattern, and $(awk -F '\t' '$4 == "" { print $1 }' <<<"$rest") already does"
  fi
  [[ -n "$port" ]] || port="$(awk -F '\t' -v name="$1" '$1 == name && $2 != "-" { print $2 }' "$panels" 2>/dev/null || true)"
  [[ -n "$port" ]] || port="$(free_port)"
  mkdir -p "$config"
  { [[ -z "$rest" ]] || printf '%s\n' "$rest"; printf '%s\t%s\t%s\t%s\n' "$1" "$port" "$2" "$3"; } |
    awk -F '\t' '$4 != "" { print; next } { last = $0 } END { if (last) print last }' >"$panels.new"
  mv -f "$panels.new" "$panels"
}

job_file() { # label, log, program and its arguments
  local job="$1" log="$2" part
  shift 2
  cat <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$job</string>
  <key>ProgramArguments</key><array>
$(for part in "$@"; do printf '    <string>%s</string>\n' "$part"; done)
  </array>
  <key>EnvironmentVariables</key><dict><key>PATH</key><string>/usr/bin:/bin:/usr/sbin:/sbin</string></dict>
  <key>WorkingDirectory</key><string>$root</string>
  <key>StandardOutPath</key><string>$log</string>
  <key>StandardErrorPath</key><string>$log</string>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>30</integer>
</dict></plist>
PLIST
}

ips() { # address: the IPs of this computer that it stands for
  dscacheutil -q host -a name "$1" | awk '/^ip(v6)?_address:/ { print $2 }' | sort -u |
    { grep -xF -f <(ifconfig | awk '$1 ~ /^inet6?$/ { sub(/%.*/, "", $2); print $2 }') || true; } | { grep -vE '^(127\.|::1$|fe80:)' || true; }
}

# The panel answers only to the name localhost. This web server, which macOS brings, takes the address and
# passes each request on under that name. It refuses every other name, so that a page of another site can't
# point its own name here, and leaves the origin of other sites as it is, which the panel refuses. It also refuses
# /mcp, where any program could act as an agent without a key and attach this computer's files.
write_proxy() { # name, address, port
  local ip conf="$root/proxy/$1.conf"
  mkdir -p "$root/proxy"
  {
    for ip in $(ips "$2"); do [[ "$ip" == *:* ]] && echo "Listen [$ip]:$3" || echo "Listen $ip:$3"; done
    cat <<CONF
ServerRoot "/usr"
ServerName $2
PidFile "$root/proxy/$1.pid"
Mutex "file:$root/proxy" default
ErrorLog "$root/logs/$1.log"
LogLevel error
LoadModule mpm_event_module libexec/apache2/mod_mpm_event.so
LoadModule unixd_module libexec/apache2/mod_unixd.so
LoadModule authz_core_module libexec/apache2/mod_authz_core.so
LoadModule headers_module libexec/apache2/mod_headers.so
LoadModule proxy_module libexec/apache2/mod_proxy.so
LoadModule proxy_http_module libexec/apache2/mod_proxy_http.so
LoadModule proxy_wstunnel_module libexec/apache2/mod_proxy_wstunnel.so
<Location "/">
  Require expr "%{HTTP_HOST} == '$2:$3'"
</Location>
<Location "/mcp">
  Require all denied
</Location>
RequestHeader set Origin "http://localhost:$3" "expr=%{HTTP:Origin} == 'http://$2:$3'"
RequestHeader unset Referer
ProxyAddHeaders Off
ProxyTimeout 3600
ProxyPass "/" "http://localhost:$3/" flushpackets=on upgrade=websocket
CONF
  } >"$conf"
  /usr/sbin/httpd -t -f "$conf" >/dev/null 2>&1 || fail "the web server refuses $conf"
}

start() { # name
  local job port address
  job="$(label "$1")"
  IFS=$'\t' read -r port address < <(awk -F '\t' -v name="$1" '$1 == name { print $2 "\t" $3 }' "$panels")
  mkdir -p "$agents" "$root/data/$1" "$root/logs"
  chmod 700 "$root/data" "$root/data/$1"
  forget "$1"
  job_file "$job" "$root/logs/$1.log" "$root/run" "$1" inbox --no-open >"$agents/$job.plist"
  launchctl bootstrap "$domain" "$agents/${job:?}.plist"
  for _ in $(seq 100); do ! answers "$port" || break; sleep 0.2; done
  answers "$port" || fail "$1 does not answer. Its log is $root/logs/$1.log"
  if [[ "$address" != - ]]; then
    write_proxy "$1" "$address" "$port"
    job_file "$job.address" "$root/logs/$1.log" /usr/sbin/httpd -D FOREGROUND -f "$root/proxy/$1.conf" >"$agents/$job.address.plist"
    launchctl bootstrap "$domain" "$agents/${job:?}.address.plist"
    for _ in $(seq 50); do ! curl -fs -m 2 -o /dev/null "$(url "$address" "$port")" || break; sleep 0.2; done
    curl -fs -m 2 -o /dev/null "$(url "$address" "$port")" || fail "$1 does not answer at $address. Its log is $root/logs/$1.log"
  fi
  echo "$1: $(url "$address" "$port")"
}

names() { [[ ! -f "$panels" ]] || cut -f1 "$panels"; }

read_panel() { # <name>[@<address>][=<pattern>]: sets name, address and pattern
  local left="${1%%=*}"
  name="${left%%@*}" address=- pattern=""
  [[ "$1" != *=* ]] || pattern="${1#*=}"
  [[ "$left" != *@* ]] || address="${left#*@}"
  [[ "$name" =~ ^[a-z][a-z0-9-]*$ ]] || fail "name a panel with small letters, digits and dashes, not \"$name\""
  [[ "$1" != *$'\t'* ]] || fail "a pattern can't hold a tab"
  grep -E -- "$pattern" </dev/null >/dev/null 2>&1 || (($? == 1)) || fail "\"$pattern\" is not a pattern that grep -E takes"
}

has_key() { # name, URL
  [[ -s "$config/panel-$1.key" ]] && curl -fs -m 10 -o /dev/null -H "@$config/panel-$1.key" -H 'Content-Type: application/json' \
    -d '{"tool": "whoami", "arguments": {}}' "$2/api/inbox/agent/call"
}
new_key() { # URL, the key's name in the panel: prints the panel's id for it and the key
  local made
  made="$(curl -fsS -m 20 -H 'Content-Type: application/json' -d "$(jq -cn --arg name "$2" '{$name, preset: "other"}')" \
    "$1/api/inbox/cloud-agents")" || return 1
  # The pairing is a prefix, a dot, and JSON in Base64 for URLs, whose "t" is the key.
  jq -er '[.agent.session, (.pairing | split(".")[1] | gsub("-"; "+") | gsub("_"; "/") | . + ("=" * ((4 - length % 4) % 4)) | @base64d | fromjson.t)] | @tsv' <<<"$made"
}
take_back() { # URL, the panel's id for the key, whose key it is
  curl -fs -m 10 -o /dev/null -H 'Content-Type: application/json' -d '{}' "$1/api/inbox/cloud-agents/$2/remove" ||
    echo "$1 still knows $3 key. Take it back there: Settings, Cloud agents." >&2
}
make_key() { # name, URL
  local made session token
  made="$(new_key "$2" "$(hostname | cut -d. -f1)")" || fail "$2 gives no key"
  IFS=$'\t' read -r session token <<<"$made"
  mkdir -p "$config" "$root/data/$1"
  (umask 077; printf 'Authorization: Bearer %s\n' "$token" >"$config/panel-$1.key")
  printf '%s\n' "$session" >"$root/data/$1/agent"
}
drop_key() { # name, URL
  [[ ! -e "$root/data/$1/cloud" ]] || take_back "$2" "$(cut -f2 "$root/data/$1/cloud")" "the cloud machines'"
  take_back "$2" "$(cat "$root/data/$1/agent" 2>/dev/null)" "this computer's"
  rm -f "$config/panel-$1.key" "$root/data/$1/"{agent,cloud}
}

panel_api() { # port, path, JSON
  curl -fsS -m 30 -H 'Content-Type: application/json' -H "Origin: http://localhost:$1" --data-binary @- "http://localhost:$1/api/inbox/$2" <<<"$3"
}

# "$root/data/<panel>/cloud" holds the relay's address, or "-" for a panel on another computer, and the id of the key, and
# is there only while a key is.
end_key() { # name
  local port session cloud="$root/data/$1/cloud"
  [[ -e "$cloud" ]] || return 0
  port="$(awk -F '\t' -v name="$1" '$1 == name { print $2 }' "$panels")"
  session="$(cut -f2 "$cloud")"
  [[ -z "$session" ]] || panel_api "$port" "cloud-agents/$(jq -rn --arg id "$session" '$id | @uri')/remove" '{}' >/dev/null ||
    fail "$1 did not end its key, so nothing changed. See: setup-panel.sh status"
  forget "$1"
  # The panel keeps its mailbox at the relay in this file, and would stay at that relay.
  rm -f "$cloud" "$root/data/$1/inbox/relay.json"
}

# Cloud machines call a panel on a server with a key, and no relay.
cloud_on_server() { # name, URL, command: gives them a new key, or with "off" ends it
  local name="$1" address="$2" old="" made session token pattern
  shift 2
  old="$(cut -f2 "$root/data/$name/cloud" 2>/dev/null || true)"
  if [[ "$*" == off ]]; then
    [[ -z "$old" ]] || take_back "$address" "$old" "the cloud machines'"
    rm -f "$root/data/$name/cloud"
    echo "No cloud machine can reach it now. Delete the secret CHRISFLS_STACK_PANEL there too."
    return
  fi
  [[ "$1" != --relay ]] || fail "cloud machines call $address themselves, so it takes no relay"
  [[ "$address" == https://* ]] || fail "cloud machines call $address from the internet, so it must start with https://"
  command -v "$1" >/dev/null || fail "there is no command $1"
  made="$(new_key "$address" "Cloud machines")" || fail "$address gives no key"
  IFS=$'\t' read -r session token <<<"$made"
  pattern="$(awk -F '\t' -v name="$name" '$1 == name { print $4 }' "$panels")"
  if ! jq -cn --arg name "$name" --arg url "$address/" --arg pattern "$pattern" --arg key "$token" '$ARGS.named' | "$@"; then
    take_back "$address" "$session" "the new"
    fail "$1 did not take the key, so it was ended"
  fi
  mkdir -p "$root/data/$name"
  printf -- '-\t%s\n' "$session" >"$root/data/$name/cloud"
  [[ -z "$old" ]] || take_back "$address" "$old" "the old"
  watch_replies
  echo "Cloud machines with that secret reach $name at $address, if its web server lets them reach /api/inbox/agent/call from the internet." >&2
}

# The job that brings replies here: into Amp threads from the panels on this Mac, and into T3 Code and Amp threads from
# those on other computers.
watch_replies() {
  local path="" tool
  if [[ "$(uname)" == Darwin ]]; then stop_job "$watch"
  elif crontab -l 2>/dev/null | grep -qF "# $watch"; then crontab -l | { grep -vF "# $watch" || true; } | crontab -; pkill -f "$root/[p]anel.sh watch" || true; fi
  if [[ -z "$(names)" ]] || { ! command -v amp >/dev/null && ! cut -f2 "$panels" | grep -qxe -; }; then
    rm -f "$root/watch" "$root/panel.sh" "$root/watch.lock"
    return
  fi
  for tool in t3 amp jq curl bash; do
    ! command -v "$tool" >/dev/null || path+="$(dirname "$(command -v "$tool")"):"
  done
  mkdir -p "$root/logs"
  cp "$here/panel.sh" "$root/panel.sh"
  cat >"$root/watch" <<WATCH
#!/bin/sh
# Written by setup-panel.sh.
export PATH="$path\$PATH" CHRISFLS_STACK_CONFIG_ROOT='$config' XDG_DATA_HOME='${root%/chrisfls-stack/panel}'
exec bash '$root/panel.sh' watch
WATCH
  chmod 755 "$root/watch"
  if [[ "$(uname)" == Darwin ]]; then
    mkdir -p "$agents"
    job_file "$watch" "$root/logs/watch.log" "$root/watch" >"$agents/$watch.plist"
    launchctl bootstrap "$domain" "$agents/${watch:?}.plist"
  else
    { crontab -l 2>/dev/null || true; echo "* * * * * flock -n '$root/watch.lock' '$root/watch' >>'$root/logs/watch.log' 2>&1 # $watch"; } | crontab -
  fi
}

command="${1:-}"
[[ $# -eq 0 ]] || shift
case "$command" in
  install)
    (($#)) || usage
    [[ "$(uname)" == Darwin ]] || fail "it installs only on a Mac for now"
    command -v jq >/dev/null || fail "panel.sh needs jq"
    for panel in "$@"; do
      read_panel "$panel"
      [[ -z "$(elsewhere "$name")" ]] || fail "$name runs on another computer. Remove it here first"
      [[ "$address" != - ]] || continue
      [[ "$address" =~ ^[A-Za-z0-9.-]+$ ]] || fail "\"$address\" is not a name or an IPv4 address"
      [[ -n "$(ips "$address")" ]] || fail "$address is not an address of this computer on a network"
    done
    download
    write_run
    for panel in "$@"; do read_panel "$panel"; write_panel "$name" "$address" "$pattern"; done
    for name in $(names); do [[ -n "$(elsewhere "$name")" ]] || start "$name"; done
    watch_replies
    ;;
  connect)
    (($#)) || usage
    for tool in jq curl; do command -v "$tool" >/dev/null || fail "panel.sh needs $tool"; done
    [[ "$(uname)" == Darwin ]] || { command -v crontab && command -v flock; } >/dev/null || fail "it needs cron and flock"
    for panel in "$@"; do
      read_panel "$panel"
      address="${address%/}"
      [[ "$address" =~ ^https?://[A-Za-z0-9.-]+(:[0-9]+)?$ ]] || fail "\"$address\" is not an address such as https://panel.example.com"
      ! grep -qxF -- "$name" <<<"$(names)" || [[ "$(elsewhere "$name")" == "$address" ]] || fail "$name is another panel. Remove it first"
      curl -fsS -m 10 -o /dev/null "$address/" || fail "no panel answers at $address"
    done
    for panel in "$@"; do
      read_panel "$panel"
      address="${address%/}"
      has_key "$name" "$address" || make_key "$name" "$address"
      write_panel "$name" "$address" "$pattern" -
      echo "$name: $address/"
    done
    watch_replies
    ;;
  program)
    download
    echo "$root/bin/plannotator-$version"
    ;;
  cloud)
    name="${1:-}" relay=https://relay.plannotator.ai
    (($# > 1)) || usage
    grep -qxF -- "$name" <<<"$(names)" || fail "no panel is named $name"
    shift
    address="$(elsewhere "$name")"
    [[ -z "$address" ]] || { cloud_on_server "$name" "$address" "$@"; exit 0; }
    if [[ "$1" == --relay ]]; then
      relay="${2:-}"
      relay="${relay%/}"
      [[ "$relay" =~ ^(https://[A-Za-z0-9.-]+|http://localhost)(:[0-9]+)?$ ]] || fail "give the relay's address as https://<name>, with nothing after the name"
      shift 2
    fi
    (($#)) || usage
    end_key "$name"
    if [[ "$*" == off ]]; then
      start "$name"
      echo "No cloud machine can reach it now. Delete the secret CHRISFLS_STACK_PANEL there too."
      exit 0
    fi
    command -v "$1" >/dev/null || fail "there is no command $1"
    undo() { end_key "$name" && start "$name" >/dev/null; fail "$1"; }
    printf '%s\t\n' "$relay" >"$root/data/$name/cloud"
    start "$name"
    IFS=$'\t' read -r port address pattern < <(awk -F '\t' -v name="$name" '$1 == name { print $2 "\t" $3 "\t" $4 }' "$panels")
    made="$(panel_api "$port" cloud-agents '{"name": "Cloud machines", "preset": "other"}')" || undo "the panel made no key"
    printf '%s\t%s\n' "$relay" "$(jq -r .agent.session <<<"$made")" >"$root/data/$name/cloud"
    pairing="$(jq -r '.pairing // .setup.pairing // ""' <<<"$made")"
    # A key made while the relay does not answer never works, so try it the way a cloud machine will.
    HOME="$root/home" PLANNOTATOR_DATA_DIR="$root/home" PLANNOTATOR_PAIRING="$pairing" "$root/bin/plannotator-$version" \
      inbox call read_thread - <<<'{"limit": 1}' >/dev/null || undo "the key does not work through $relay, so it was ended"
    jq -cn --arg name "$name" --arg url "$(url "$address" "$port")" --arg pattern "$pattern" --arg pairing "$pairing" '$ARGS.named' |
      "$@" || undo "$1 did not take the key, so it was ended"
    echo "Cloud machines with that secret reach $name through $relay."
    ;;
  status)
    [[ -n "$(names)" ]] || { echo "No panel is set up."; exit 1; }
    while IFS=$'\t' read -r name port address pattern; do
      if [[ "$port" == - ]]; then
        state="connected"
        has_key "$name" "$address" || state="not reached, or without its key"
        echo "$name: $address/, $state, for ${pattern:-every other project}"
        [[ ! -e "$root/data/$name/cloud" ]] || echo "  Cloud machines with its key reach it at that address."
        continue
      fi
      state=running
      answers "$port" || state="not running, see $root/logs/$name.log"
      [[ "$address" == - ]] || curl -fs -m 2 -o /dev/null "$(url "$address" "$port")" || state="not reached at its address, see $root/logs/$name.log"
      echo "$name: $(url "$address" "$port"), $state, for ${pattern:-every other project}"
      ! ls "$root/data/$name/brought/"*.first >/dev/null 2>&1 || echo "  An Amp thread did not take a reply yet, see $root/logs/watch.log"
      [[ ! -e "$root/data/$name/cloud" ]] || echo "  Cloud machines with its key reach it through $(cut -f1 "$root/data/$name/cloud")."
    done <"$panels"
    ;;
  remove)
    for name in "$@"; do grep -qxF -- "$name" <<<"$(names)" || fail "no panel is named $name"; done
    for name in ${@:-$(names)}; do
      address="$(elsewhere "$name")"
      if [[ -n "$address" ]]; then drop_key "$name" "$address"; else end_key "$name"; forget "$name"; fi
      awk -F '\t' -v name="$name" '$1 != name' "$panels" >"$panels.new" && mv -f "$panels.new" "$panels"
    done
    watch_replies
    if [[ -z "$(names)" ]]; then rm -rf "${root:?}/bin" "${root:?}/run" "${root:?}/home" "${root:?}/logs" "${root:?}/proxy" "${root:?}/quiet" "$panels"; fi
    echo "Removed. The questions and files of each panel are still in $root/data."
    ;;
  *) usage ;;
esac
