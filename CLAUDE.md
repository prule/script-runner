# ScriptRunner

A macOS menu bar app that runs scripts from a chosen folder. `./run build` packages `build/ScriptRunner.app`; `./run` alone lists every task.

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

release-please sets the version (`documentation/commits.md`): on every push to `main` its workflow opens or updates a release PR, and merging that PR bumps `CFBundleShortVersionString` in `Info.plist` from the Conventional Commits since the last release, writes `CHANGELOG.md` and tags the release. Never bump the version by hand. `scripts/build-app.sh` sets `CFBundleVersion` to the git commit, and the About panel shows it in brackets after the version (`technologies/about.md`).

## Quality gates

- Done means `./run verify` passes: swift-format lint (`.swift-format`), `swift test` (Swift Testing), then the bundle build. `./run test` formats first, for use while working.
- `./run setup` once per clone: pre-commit formats staged Swift files, pre-push runs `./run verify`. There is no CI build, because every check needs macOS; the only workflow is release-please.
- Swift 6 language mode. Fix a data-race diagnostic at its cause, never with `@unchecked Sendable`.

## Deviations from the constitution

None. The one third-party dependency, Yams, is the case made in `docs/adr/0001-yams-for-the-yaml-menu-config.md`.
