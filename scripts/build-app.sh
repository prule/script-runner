#!/usr/bin/env bash
# Builds build/ScriptRunner.app, ad-hoc signed for local use. ./run dev and ./run build call it.
#
#   scripts/build-app.sh            release build
#   scripts/build-app.sh --debug    faster debug build
#   scripts/build-app.sh --run      build, then launch
set -euo pipefail
cd "$(dirname "$0")/.."

config=release
launch=0
for arg in "$@"; do
  case "$arg" in
    --debug) config=debug ;;
    --release) config=release ;;
    --run) launch=1 ;;
    *)
      echo "unknown option: $arg" >&2
      exit 2
      ;;
  esac
done

swift build -c "$config"

app=build/ScriptRunner.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$(swift build -c "$config" --show-bin-path)/ScriptRunner" "$app/Contents/MacOS/"
cp Info.plist "$app/Contents/"
cp AppIcon.icns "$app/Contents/Resources/"
# The commit is the build number, which the About panel shows in brackets after the version.
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $(git describe --always --dirty 2>/dev/null || echo unknown)" "$app/Contents/Info.plist"
codesign --force --sign - "$app"
echo "Built $app"

if [ "$launch" = 1 ]; then
  open "$app"
fi
