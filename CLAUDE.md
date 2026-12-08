# ScriptRunner

A macOS menu bar app that runs scripts from a chosen folder. `./build.sh` tests, builds and packages `build/ScriptRunner.app`.

## Versioning

release-please sets the version (the constitution's `documentation/commits.md`, at github.com/prule/principles): on every push to `main` its workflow opens or updates a release PR, and merging that PR bumps `CFBundleShortVersionString` in `Info.plist` from the Conventional Commits since the last release, writes `CHANGELOG.md` and tags the release. Never bump the version by hand. `build.sh` sets `CFBundleVersion` to the git commit, and the About panel shows it in brackets after the version.
