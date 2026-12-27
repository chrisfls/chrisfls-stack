#!/usr/bin/env bash
# Start the panel and the web server in front of it. The Dockerfile beside this file runs it in the container.
# Reads PANEL_URL, the address the user opens. Every other name is refused.
export PANEL_ORIGIN="${PANEL_URL%/}"
export PANEL_HOST="${PANEL_ORIGIN#*://}"
export PLANNOTATOR_INBOX_PUBLIC_URL="$PANEL_ORIGIN/"

plannotator inbox --no-open &
caddy run --config /etc/panel/Caddyfile &
# When one of them ends, the container ends, and Docker starts both again.
wait -n
exit 1
