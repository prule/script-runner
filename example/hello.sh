#!/usr/bin/env bash
set -euo pipefail
if [[ "${1:-}" == "--fail" ]]; then
  echo "Something went wrong" >&2
  exit 1
fi
echo "Hello, ${1:-there}!"
