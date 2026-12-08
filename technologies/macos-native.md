# Native macOS

A macOS-only tool that lives in the menu bar or works closely with the OS: SwiftUI and AppKit, built with Swift Package Manager and nothing else.

## Rules for agents
- **SwiftPM only.** `Package.swift` declares an executable target and a Swift Testing target. Never add an `.xcodeproj` or call `xcodebuild`: the app must build and test with the Command Line Tools alone.
- Assemble the `.app` with a committed script: `swift build`, copy the binary and `Info.plist` into `Contents/`, then ad-hoc sign it (`codesign --sign -`). Notifications, global hot keys and pasteboard access need the bundle and its signature; use `swift run` for logic only.
- Use `swift-tools-version: 6.0` or later, so Swift 6 mode checks concurrency strictly. Fix a data-race diagnostic at its cause. Never silence one in app code with `@unchecked Sendable` or `nonisolated(unsafe)`; a test stub may, with a comment saying why.
- Add no third-party dependency unless a proposal makes the case.
- Keep decisions in plain structs and enums, tested with Swift Testing, and keep views thin — `../patterns/functional-core-imperative-shell.md`. Stub I/O at the edge: a `URLProtocol` for HTTP, a temporary directory for files.
- Format with swift-format, configured in a committed `.swift-format`. The pre-commit hook formats staged files only (`formatting.md`).
- There is no CI build. The pre-push hook builds the bundle and runs `swift test` (`quality-gates.md`). release-please still runs on a Linux runner and bumps `CFBundleShortVersionString`; the build script sets `CFBundleVersion` to the commit (`about.md`).
- A SwiftPM app has no e2e suite. Check a UI change by running the app (`../workflow/verification.md`). Swift 6 adds runtime isolation checks that can crash code the compiler accepted, so run a concurrency change in the app, not only in tests.
- Use standard controls. Give every icon-only control an `accessibilityLabel`, and check new screens with VoiceOver or Accessibility Inspector (`accessibility.md`).

## Releasing
Ad-hoc signing is enough on the developer's own Mac. Before anyone else runs it: a Developer ID signature and notarisation. Record the gap in `CLAUDE.md` until then.

## Deviate when
The app must also run on Windows or Linux: use Electron (`electron.md`). It needs a UI test suite through XCUITest, which requires an Xcode project: record that in an ADR.

## Smells
An `.xcodeproj`, `xcodebuild` in a script, `@unchecked Sendable` added to quiet a warning, business logic in a `View` body, a test that reaches the network, `UNUserNotificationCenter.current()` called without checking for a bundle identifier.
