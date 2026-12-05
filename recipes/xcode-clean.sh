#!/usr/bin/env bash
# Deletes Xcode's DerivedData (build caches Xcode recreates) and simulators
# for runtimes that are no longer installed.
set -euo pipefail
dd="$HOME/Library/Developer/Xcode/DerivedData"
size=$(du -sh "$dd" 2>/dev/null | cut -f1 || true)
rm -rf "$dd"
xcrun simctl delete unavailable 2>/dev/null || true
echo "Cleared DerivedData (${size:-0B})"
