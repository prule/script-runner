#!/usr/bin/env bash
# Builds build/ScriptRunner.app (unsigned, ad-hoc signed for local use).
set -euo pipefail
cd "$(dirname "$0")"

# Format first, then fail on what is left. In CI (CI is set) only check.
swift_paths=(Package.swift Sources Tests)
if [ -z "${CI:-}" ]; then
  swift format --in-place --recursive --parallel "${swift_paths[@]}"
fi
swift format lint --strict --recursive --parallel "${swift_paths[@]}"

swift test
swift build -c release

app=build/ScriptRunner.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$(swift build -c release --show-bin-path)/ScriptRunner" "$app/Contents/MacOS/"
cp Info.plist "$app/Contents/"
# The commit is the build number, which the About panel shows in brackets after the version.
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $(git describe --always --dirty 2>/dev/null || echo unknown)" "$app/Contents/Info.plist"
codesign --force --sign - "$app"
echo "Built $app — drag it to /Applications and open it."
