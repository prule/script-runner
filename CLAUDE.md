# ScriptRunner

A macOS menu bar app that runs scripts from a chosen folder. `./build.sh` tests, builds and packages `build/ScriptRunner.app`.

## Versioning

Every PR bumps the version in `Info.plist`. Bump `CFBundleShortVersionString` by the PR's Conventional Commit type: `fix` → patch, `feat` → minor, `!` or `BREAKING CHANGE` → major, anything else → patch. Leave `CFBundleVersion` alone: `build.sh` replaces it in the bundle with the git commit, and the About panel shows that in brackets after the version.
