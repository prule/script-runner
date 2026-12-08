# About Item

Every app says what it is and which build is running: an About item with the version, the build and where to find more.

## Rules for agents
- Put an About item in the app's menu: the app menu on the desktop, a menu bar app's menu or panel, the main menu of a web app.
- Show the version, the build number and the git commit the build came from. Where the build number is the commit, show it once.
- Link to the GitHub repo when the repo is public, and to the app's website when it has one.
- Take every value from the build, never a constant in code. The version comes from the release (`../documentation/commits.md`). The commit comes from `git describe --always --dirty` at build time: `CFBundleVersion` in a macOS bundle, a Vite `define`, Spring Boot's `git.properties`.
- Never bump a build number by hand. Where the platform has one, the build script sets it to the commit.
- Put "Send Feedback…" beside it (`feedback.md`).
- On macOS, use the standard About panel (`orderFrontStandardAboutPanel`) and put the links in its credits. Do not build a custom window.

## Deviate when
A library, CLI or headless service has no menu. Report the same values from `--version` or an info endpoint (Actuator `/info`) instead.

## Smells
A version string hard-coded in source, every build showing "1.0 (1)", a running build nobody can trace to a commit, a private repo's URL shown to users.
