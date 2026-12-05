#!/usr/bin/env bash
# Stops whatever is listening on a TCP port, such as a dev server left running.
set -euo pipefail
port="${1:?usage: kill-port.sh <port>}"
pids=$(lsof -nP -iTCP:"$port" -sTCP:LISTEN -t || true)
if [[ -z "$pids" ]]; then
  echo "Nothing is listening on port $port"
  exit 0
fi
ps -o pid=,comm= -p "${pids//$'\n'/,}"
# shellcheck disable=SC2086  # one PID per word
kill $pids
echo "Stopped $(wc -w <<<"$pids" | tr -d ' ') process(es) on port $port"
