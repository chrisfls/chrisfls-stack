#!/usr/bin/env bash
# Install, on a Mac, the panel where agents ask questions and report results: Plannotator Inbox
# (https://github.com/backnotprop/plannotator), in one fixed version. Or connect this computer, a Mac or Linux, to
# one that panel-server/compose.yaml runs on a server. scripts/panel.sh talks to both.
#
# Usage: setup-panel.sh install <name>[@<address>][=<pattern>]...
#   Makes each panel, with its own data and address, and keeps it running. A project belongs to the first
#   panel whose pattern, an extended regular expression, matches one of its Git remotes, and otherwise to the
#   one without a pattern. Run it again to add a panel or change one.
#   A panel opens only on this computer. With an address, a name or IP of this computer on a private network
#   such as a VPN, it opens there too, without a password: whoever reaches the address can read and answer.
#   Example: setup-panel.sh install 'work@mac.vpn.example=github.com[:/]acme/' personal
# Usage: setup-panel.sh connect <name>@<URL>[=<pattern>]...
#   Uses the panel that runs on a server, with a key of this computer's own, and keeps a small job running that
#   brings your replies into the T3 Code threads here. Patterns work as above.
#   Example: setup-panel.sh connect personal@https://panel.example.com
# Usage: setup-panel.sh status
# Usage: setup-panel.sh remove [<name>]...
#   Stops and removes these panels, or every panel, and leaves their data, whose folder it prints. One on a server
#   goes on, without this computer's key.
#
# The panel's normal first start edits the settings of other agent programs and contacts its maker. The "run"
# file that this script writes switches all of that off, gives the panel a home folder of its own, and is the
# only way the panel starts, so the switches hold for every call.
#
# To update the panel: read what changed, then change the version and both hashes below. The hashes are those
# of the release's plannotator-darwin-*.tar.xz files.
#
# Environment variables it reads:
#   CHRISFLS_STACK_CONFIG_ROOT, or else XDG_CONFIG_HOME: where the "panels" file is, in chrisfls-stack/ under
#     the second, which defaults to ~/.config.
#   XDG_DATA_HOME: where the program and the panels' data are, in chrisfls-stack/panel/. Default ~/.local/share.
#   CHRISFLS_STACK_PANEL_ARCHIVE: a downloaded archive to install in place of a download.
set -euo pipefail

version=0.29.57
case "$(uname -m)" in
  arm64) build=arm64 hash=4e464e53efb84f9ad825914d364757df7fd66e1ebfc711dae11f1c2160cc5e4e ;;
  *) build=x64 hash=49f4433b1c7cd500c2a0dabb358dabf50f02c2b1374c95842c1a9d21d1980096 ;;
esac

root="${XDG_DATA_HOME:-$HOME/.local/share}/chrisfls-stack/panel"
config="${CHRISFLS_STACK_CONFIG_ROOT:-${XDG_CONFIG_HOME:-$HOME/.config}/chrisfls-stack}"
panels="$config/panels"
agents="$HOME/Library/LaunchAgents"
domain="gui/$(id -u)"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
watch=chrisfls-stack.panel-watch

usage() { sed -n '6,21s/^# \{0,1\}//p' "${BASH_SOURCE[0]}" >&2; exit 2; }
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
on_server() { awk -F '\t' -v name="$1" '$1 == name && $2 == "-" { print $3 }' "$panels" 2>/dev/null || true; } # name: its URL

download() {
  local program="$root/bin/plannotator-$version" folder archive
  [[ ! -x "$program" ]] || return 0
  folder="$(mktemp -d)"
  archive="${CHRISFLS_STACK_PANEL_ARCHIVE:-$folder/panel.tar.xz}"
  [[ -f "$archive" ]] || curl -fsSL -o "$archive" \
    "https://github.com/backnotprop/plannotator/releases/download/v$version/plannotator-darwin-$build.tar.xz"
  if [[ "$(shasum -a 256 "$archive" | cut -d' ' -f1)" != "$hash" ]]; then
    rm -rf "$folder"
    fail "the download is not the version this script was checked with, so nothing was installed"
  fi
  mkdir "$folder/out"
  tar -xf "$archive" -C "$folder/out"
  mkdir -p "$root/bin"
  mv "$(find "$folder/out" -type f -name 'plannotator*' -size +10M | head -n 1)" "$program"
  chmod 755 "$program"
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
# Change no other program, add no instructions to agents, contact nobody, stay on this computer.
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
write_panel() { # name, address, pattern, port or "-" for one on a server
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
make_key() { # name, URL
  local made token
  made="$(curl -fsS -m 20 -H 'Content-Type: application/json' -d "$(jq -cn --arg name "$(hostname | cut -d. -f1)" '{$name, preset: "other"}')" \
    "$2/api/inbox/cloud-agents")" || fail "$2 gives no key"
  # The pairing is a prefix, a dot, and JSON in Base64 for URLs, whose "t" is the key.
  token="$(jq -r '.pairing | split(".")[1] | gsub("-"; "+") | gsub("_"; "/") | . + ("=" * ((4 - length % 4) % 4)) | @base64d | fromjson.t' <<<"$made")"
  mkdir -p "$config" "$root/data/$1"
  (umask 077; printf 'Authorization: Bearer %s\n' "$token" >"$config/panel-$1.key")
  jq -r .agent.session <<<"$made" >"$root/data/$1/agent"
}
drop_key() { # name, URL
  curl -fs -m 10 -o /dev/null -H 'Content-Type: application/json' -d '{}' \
    "$2/api/inbox/cloud-agents/$(cat "$root/data/$1/agent" 2>/dev/null)/remove" ||
    echo "$2 still knows this computer's key. Take it back there: Settings, Cloud agents." >&2
  rm -f "$config/panel-$1.key" "$root/data/$1/agent"
}

# The job that brings replies here, while a panel on a server is connected.
watch_servers() {
  local path="" tool
  if [[ "$(uname)" == Darwin ]]; then stop_job "$watch"
  elif crontab -l 2>/dev/null | grep -qF "# $watch"; then crontab -l | grep -vF "# $watch" | crontab -; pkill -f "$root/[p]anel.sh watch" || true; fi
  if ! cut -f2 "$panels" 2>/dev/null | grep -qxe -; then rm -f "$root/watch" "$root/panel.sh" "$root/watch.lock"; return; fi
  for tool in t3 jq curl bash; do
    ! command -v "$tool" >/dev/null || path+="$(dirname "$(command -v "$tool")"):"
  done
  mkdir -p "$root/logs"
  cp "$here/panel.sh" "$root/panel.sh"
  cat >"$root/watch" <<WATCH
#!/bin/sh
# Written by setup-panel.sh connect.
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
      [[ -z "$(on_server "$name")" ]] || fail "$name is on a server. Remove it first"
      [[ "$address" != - ]] || continue
      [[ "$address" =~ ^[A-Za-z0-9.-]+$ ]] || fail "\"$address\" is not a name or an IPv4 address"
      [[ -n "$(ips "$address")" ]] || fail "$address is not an address of this computer on a network"
    done
    download
    write_run
    for panel in "$@"; do read_panel "$panel"; write_panel "$name" "$address" "$pattern"; done
    for name in $(names); do [[ -n "$(on_server "$name")" ]] || start "$name"; done
    ;;
  connect)
    (($#)) || usage
    for tool in jq curl; do command -v "$tool" >/dev/null || fail "panel.sh needs $tool"; done
    [[ "$(uname)" == Darwin ]] || { command -v crontab && command -v flock; } >/dev/null || fail "it needs cron and flock"
    for panel in "$@"; do
      read_panel "$panel"
      address="${address%/}"
      [[ "$address" =~ ^https?://[A-Za-z0-9.-]+(:[0-9]+)?$ ]] || fail "\"$address\" is not an address such as https://panel.example.com"
      ! grep -qxF -- "$name" <<<"$(names)" || [[ "$(on_server "$name")" == "$address" ]] || fail "$name is another panel. Remove it first"
      curl -fsS -m 10 -o /dev/null "$address/" || fail "no panel answers at $address"
    done
    for panel in "$@"; do
      read_panel "$panel"
      address="${address%/}"
      has_key "$name" "$address" || make_key "$name" "$address"
      write_panel "$name" "$address" "$pattern" -
      echo "$name: $address/"
    done
    watch_servers
    ;;
  status)
    [[ -n "$(names)" ]] || { echo "No panel is set up."; exit 1; }
    while IFS=$'\t' read -r name port address pattern; do
      if [[ "$port" == - ]]; then
        state="connected"
        has_key "$name" "$address" || state="not reached, or without its key"
        echo "$name: $address/, $state, for ${pattern:-every other project}"
        continue
      fi
      state=running
      answers "$port" || state="not running, see $root/logs/$name.log"
      [[ "$address" == - ]] || curl -fs -m 2 -o /dev/null "$(url "$address" "$port")" || state="not reached at its address, see $root/logs/$name.log"
      echo "$name: $(url "$address" "$port"), $state, for ${pattern:-every other project}"
    done <"$panels"
    ;;
  remove)
    for name in "$@"; do grep -qxF -- "$name" <<<"$(names)" || fail "no panel is named $name"; done
    for name in ${@:-$(names)}; do
      address="$(on_server "$name")"
      if [[ -n "$address" ]]; then drop_key "$name" "$address"; else forget "$name"; fi
      awk -F '\t' -v name="$name" '$1 != name' "$panels" >"$panels.new" && mv -f "$panels.new" "$panels"
    done
    watch_servers
    if [[ -z "$(names)" ]]; then rm -rf "${root:?}/bin" "${root:?}/run" "${root:?}/home" "${root:?}/logs" "${root:?}/proxy" "$panels"; fi
    echo "Removed. The questions and files of each panel are still in $root/data."
    ;;
  *) usage ;;
esac
