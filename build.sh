#!/usr/bin/env bash
# Builds build/ScriptRunner.app (unsigned, ad-hoc signed for local use).
set -euo pipefail
cd "$(dirname "$0")"

swift test
swift build -c release

app=build/ScriptRunner.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$(swift build -c release --show-bin-path)/ScriptRunner" "$app/Contents/MacOS/"
cp Info.plist "$app/Contents/"
codesign --force --sign - "$app"
echo "Built $app — drag it to /Applications and open it."
