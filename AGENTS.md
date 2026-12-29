# ScriptRunner

A macOS menu bar app that runs scripts from a chosen folder. `./run build` packages `build/ScriptRunner.app`; `./run` alone lists every task.

## Conventions

Follow the engineering rules, loaded here from `docs/rules/`. Say so before deviating.

If your tool does not expand the `@` lines below, open and read each of those files before you start.

@docs/rules/rules/core.md
@docs/rules/rules/security.md
@docs/rules/rules/testing.md
@docs/rules/rules/docs.md
@docs/rules/rules/swift.md
@docs/rules/rules/app.md

`docs/rules/` is vendored from github.com/prule/engineering-rules. **Never edit it here.** Change it upstream, then pull with `git subtree pull --prefix docs/rules https://github.com/prule/engineering-rules.git main --squash`. A PR that pulls it gets a merge commit, not a squash, so the `git-subtree-split` line survives for the next pull.

## Versioning

release-please sets the version (`core.md`): on every push to `main` its workflow opens or updates a release PR, and merging that PR bumps `CFBundleShortVersionString` in `Info.plist` from the Conventional Commits since the last release, writes `CHANGELOG.md` and tags the release. Never bump the version by hand. `scripts/build-app.sh` sets `CFBundleVersion` to the git commit, and the About panel shows it in brackets after the version (`app.md`).

## Quality gates

- Done means `./run verify` passes: `./run lint` (swift-format, shellcheck, mdformat, and jscpd for duplicated code), `swift test` (Swift Testing) with the coverage gate, then the bundle build. Needs `uv` and `pnpm`; versions are pinned in `run`. `./run test` formats first, for use while working.
- `./run setup` once per clone: pre-commit formats staged Swift files, pre-push runs `./run verify`. CI runs the same check on every pull request, on a macOS runner.
- Coverage gate: at least 80% of the lines changed since `origin/main`. It sees `ScriptRunnerCore` only, because no test links the app target, so put logic in the core.
- Swift 6 language mode, with warnings as errors. Fix a data-race diagnostic at its cause, never with `@unchecked Sendable`.

## Deviations from the rules

- Pull requests run `./run verify` on a GitHub macOS runner, because this repo is public and standard runners are free there. The vendored `swift.md` forbids it until the next `docs/rules/` pull; remove this note then.

The one third-party dependency, Yams, is not a deviation: the case is made in `docs/adr/0001-yams-for-the-yaml-menu-config.md`.

## Not yet aligned with the rules

These predate the switch to the engineering rules. They are gaps to close, not choices; do not copy them.

- No `.editorconfig`.
