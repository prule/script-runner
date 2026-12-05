#!/usr/bin/env bash
# Shows free space on the startup disk.
set -euo pipefail
df -h / | awk 'NR == 2 {print $4 " free of " $2}'
