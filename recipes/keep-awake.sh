#!/usr/bin/env bash
# Keeps the Mac and display awake until you choose Stop in the menu.
# ScriptRunner's exec chain makes the app this script's parent, so -w "$PPID"
# also ends caffeinate if the app quits or crashes.
set -euo pipefail
echo "Keeping awake since $(date +%H:%M)"
exec caffeinate -di -w "$PPID"
