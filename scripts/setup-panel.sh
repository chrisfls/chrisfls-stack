#!/usr/bin/env bash
# Install, on a Mac, the panel where agents ask questions and report results: Plannotator Inbox
# (https://github.com/backnotprop/plannotator), in one fixed version. scripts/panel.sh talks to it.
#
# Usage: setup-panel.sh install <name>[=<pattern>]...
#   Makes each panel, with its own data and address, and keeps it running. A project belongs to the first
#   panel whose pattern, an extended regular expression, matches one of its Git remotes, and otherwise to the
#   one without a pattern. Run it again to add a panel or change a pattern.
#   Example: setup-panel.sh install 'work=github.com[:/]acme/' personal
# Usage: setup-panel.sh status
# Usage: setup-panel.sh remove
#   Stops and removes every panel, and leaves their data, whose folder it prints.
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

usage() { sed -n '5,13s/^# \{0,1\}//p' "${BASH_SOURCE[0]}" >&2; exit 2; }
fail() { echo "setup-panel: $*" >&2; exit 1; }
label() { printf 'chrisfls-stack.panel.%s' "${1:?a panel name}"; }
answers() { curl -fs -m 2 -o /dev/null "http://127.0.0.1:$1/"; }

stop() { # name
  local job
  job="$(label "$1")"
  launchctl bootout "$domain/${job:?}" 2>/dev/null || true
  # bootout returns before the job is gone, and a bootstrap in between fails.
  for _ in $(seq 50); do launchctl print "$domain/${job:?}" >/dev/null 2>&1 || return 0; sleep 0.2; done
  fail "$1 does not stop"
}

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

# A line per panel: name, port, pattern. The one without a pattern goes last, because it takes the rest.
write_panel() { # name, pattern
  local port rest=""
  [[ ! -f "$panels" ]] || rest="$(awk -F '\t' -v name="$1" '$1 != name' "$panels")"
  if [[ -z "$2" && -n "$rest" ]] && awk -F '\t' '$3 == "" { found = 1 } END { exit !found }' <<<"$rest"; then
    fail "only one panel can go without a pattern, and $(awk -F '\t' '$3 == "" { print $1 }' <<<"$rest") already does"
  fi
  port="$(awk -F '\t' -v name="$1" '$1 == name { print $2 }' "$panels" 2>/dev/null || true)"
  [[ -n "$port" ]] || port="$(free_port)"
  mkdir -p "$config"
  { [[ -z "$rest" ]] || printf '%s\n' "$rest"; printf '%s\t%s\t%s\n' "$1" "$port" "$2"; } |
    awk -F '\t' '$3 != "" { print; next } { last = $0 } END { if (last) print last }' >"$panels.new"
  mv -f "$panels.new" "$panels"
}

start() { # name
  local job file port
  job="$(label "$1")" file="$agents/$(label "$1").plist"
  port="$(awk -F '\t' -v name="$1" '$1 == name { print $2 }' "$panels")"
  mkdir -p "$agents" "$root/data/$1" "$root/logs"
  chmod 700 "$root/data" "$root/data/$1"
  cat >"$file" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$job</string>
  <key>ProgramArguments</key><array>
    <string>$root/run</string><string>$1</string><string>inbox</string><string>--no-open</string>
  </array>
  <key>EnvironmentVariables</key><dict><key>PATH</key><string>/usr/bin:/bin:/usr/sbin:/sbin</string></dict>
  <key>WorkingDirectory</key><string>$root</string>
  <key>StandardOutPath</key><string>$root/logs/$1.log</string>
  <key>StandardErrorPath</key><string>$root/logs/$1.log</string>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>30</integer>
</dict></plist>
PLIST
  stop "$1"
  launchctl bootstrap "$domain" "${file:?}"
  for _ in $(seq 100); do ! answers "$port" || break; sleep 0.2; done
  answers "$port" || fail "$1 does not answer. Its log is $root/logs/$1.log"
  echo "$1: http://localhost:$port/"
}

names() { [[ ! -f "$panels" ]] || cut -f1 "$panels"; }

command="${1:-}"
[[ $# -eq 0 ]] || shift
case "$command" in
  install)
    (($#)) || usage
    [[ "$(uname)" == Darwin ]] || fail "it installs only on a Mac for now"
    command -v jq >/dev/null || fail "panel.sh needs jq"
    for panel in "$@"; do
      [[ "${panel%%=*}" =~ ^[a-z][a-z0-9-]*$ ]] || fail "name a panel with small letters, digits and dashes, not \"${panel%%=*}\""
      [[ "$panel" != *$'\t'* ]] || fail "a pattern can't hold a tab"
      grep -E -- "${panel#*=}" </dev/null >/dev/null 2>&1 || (($? == 1)) || fail "\"${panel#*=}\" is not a pattern that grep -E takes"
    done
    download
    write_run
    for panel in "$@"; do
      pattern=""
      [[ "$panel" != *=* ]] || pattern="${panel#*=}"
      write_panel "${panel%%=*}" "$pattern"
    done
    for name in $(names); do start "$name"; done
    ;;
  status)
    [[ -n "$(names)" ]] || { echo "No panel is set up."; exit 1; }
    while IFS=$'\t' read -r name port pattern; do
      state=running
      answers "$port" || state="not running, see $root/logs/$name.log"
      echo "$name: http://localhost:$port/, $state, for ${pattern:-every other project}"
    done <"$panels"
    ;;
  remove)
    for name in $(names); do
      stop "$name"
      rm -f "$agents/$(label "$name").plist"
    done
    rm -rf "${root:?}/bin" "${root:?}/run" "${root:?}/home" "${root:?}/logs" "$panels"
    echo "Removed. The questions and files of each panel are still in $root/data."
    ;;
  *) usage ;;
esac
