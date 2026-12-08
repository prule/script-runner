# 0001. Yams for the YAML menu config

Date: 2026-12-08
Status: Accepted

## Context

ScriptRunner's menu is defined by the user in `scripts.yaml`. The format is documented in the README and is what every user's scripts folder already contains, so the file format is costly to change. `technologies/macos-native.md` allows a third-party dependency only when a proposal makes the case. Foundation and the Swift standard library have no YAML parser. The dependency predates the constitution; this ADR records the decision after the fact.

Options considered:

- **Switch the config to JSON or a property list**, which Foundation reads: rejected. It breaks every existing `scripts.yaml`, and hand-written JSON is a worse format for a menu people edit by hand (no comments, strict commas).
- **Write a parser for the YAML subset the menu uses**: rejected. Users already write flow lists (`args: [a, b]`), comments and quoted strings; a hand-rolled subset would reject valid YAML with confusing errors and be more code to own than the dependency.
- **Yams**: chosen. It is the de facto Swift YAML library, wraps the mature libyaml C parser, builds with SwiftPM alone, and is used only in `ScriptRunnerCore`'s `Config.parse`.

## Decision

We will keep Yams as the only third-party dependency, pinned to an exact version and bumped by Renovate. Only `Config.parse` imports it, so the rest of the app depends on the `MenuNode` tree, never on Yams types.

## Consequences

- Easier: users keep writing ordinary YAML, and parse errors from libyaml are precise.
- Harder: one external package to keep current, and a supply-chain dependency that must be reviewed when Renovate bumps it. Renovate pull requests have no CI, so check one out and run `./build.sh` before merging.
- Accepted: Yams brings a vendored C library (libyaml) into the build.
- Revisit if Foundation gains a YAML decoder, or if the config format changes for another reason.
