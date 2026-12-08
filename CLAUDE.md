# ScriptRunner

A macOS menu bar app that runs scripts from a chosen folder. `./build.sh` tests, builds and packages `build/ScriptRunner.app`.

## Versioning

Every PR bumps the version in `Info.plist`. Bump `CFBundleShortVersionString` by the PR's Conventional Commit type: `fix` → patch, `feat` → minor, `!` or `BREAKING CHANGE` → major, anything else → patch. Set `CFBundleVersion` to the same value. The About panel shows it, plus the git commit that `build.sh` stamps into the bundle.
