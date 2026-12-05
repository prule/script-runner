#!/usr/bin/env bash
# Removes stopped containers, unused networks and build cache.
# With --all, also removes every image no container uses (not just dangling ones).
# Volumes are never touched.
set -euo pipefail
if ! command -v docker >/dev/null; then
  echo "Docker is not installed" >&2
  exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "Docker is not running" >&2
  exit 1
fi
if [[ "${1:-}" == "--all" ]]; then
  docker system prune --all --force
else
  docker system prune --force
fi
# prune ends with "Total reclaimed space: …", which becomes the notification.
