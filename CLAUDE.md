# ScriptRunner

A macOS menu bar app that runs scripts from a chosen folder. `./build.sh` tests, builds and packages `build/ScriptRunner.app`.

## Conventions

Follow the engineering constitution in `docs/constitution/`:

- `principles/README.md`: universal, always apply
- `patterns/README.md`: conditional, so check "when not to use this"
- `technologies/README.md`: the default stack; this app is `technologies/macos-native.md`
- `documentation/README.md`: what to document, and where
- `workflow/README.md`: how every task is carried out

Read the five index files at the start of any task that changes code or design. Open individual files when a decision depends on them. Say so before deviating.

`docs/constitution/` is vendored from github.com/prule/principles. **Never edit it here.** Change it upstream, then pull with `git subtree pull --prefix docs/constitution constitution main --squash` (add the remote first in a fresh clone: `git remote add constitution git@github.com:prule/principles.git`). Merge that PR with a merge commit, because a squash removes the `git-subtree-split` line the next pull needs.

## Versioning

release-please sets the version (`documentation/commits.md`): on every push to `main` its workflow opens or updates a release PR, and merging that PR bumps `CFBundleShortVersionString` in `Info.plist` from the Conventional Commits since the last release, writes `CHANGELOG.md` and tags the release. Never bump the version by hand. `build.sh` sets `CFBundleVersion` to the git commit, and the About panel shows it in brackets after the version (`technologies/about.md`).

## Deviations from the constitution

These predate the constitution. Each is a gap against `technologies/macos-native.md`, not a decision, so close it when the code is next in that area:

- `swift-tools-version:5.9`, so no Swift 6 language mode.
- One third-party dependency, Yams, for parsing the YAML menu config, with no proposal on record.
- Tests use XCTest, not Swift Testing.
- No swift-format config and no git hooks: nothing formats on commit, and nothing builds and tests before a push except running `./build.sh` by hand.
