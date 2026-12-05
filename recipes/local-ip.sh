#!/usr/bin/env bash
# Copies this Mac's local network IP address to the clipboard.
set -euo pipefail
iface=$(route -n get default 2>/dev/null | awk '/interface:/ {print $2}')
ip=$(ipconfig getifaddr "${iface:-en0}" || true)
if [[ -z "$ip" ]]; then
  echo "No network connection" >&2
  exit 1
fi
printf '%s' "$ip" | pbcopy
echo "Copied $ip"
