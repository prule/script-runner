#!/usr/bin/env bash
# Fast-forwards every git repo directly inside a folder. Repos with local
# changes or diverged branches are skipped, never merged or rebased.
set -uo pipefail
root="${1:?usage: git-pull-all.sh <folder>}"
root="${root/#\~/$HOME}"   # args are not shell-expanded, so expand ~ here
pulled=0 failed=()
for dir in "$root"/*/; do
  [[ -e "$dir/.git" ]] || continue
  name=$(basename "$dir")
  echo "== $name"
  if git -C "$dir" pull --ff-only; then
    pulled=$((pulled + 1))
  else
    failed+=("$name")
  fi
done
if ((${#failed[@]})); then
  echo "Pulled $pulled; failed: ${failed[*]}"
  exit 1
fi
echo "Pulled $pulled repos"
