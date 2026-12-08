# Verification — Proof of Done

A task is done when its result is shown working, not when the code looks right.

## Rules for agents
- Before you report a task as done, run the project's done-check from `CLAUDE.md`. Report the result: passed, or the failure output.
- For a change in behaviour, add or change a test that fails without the change. Where practical, see it fail before you make it pass.
- For a change to a UI, run the app and look at it: a screenshot, the accessibility tree, or an e2e journey. Unit tests do not show layout.
- Report what you did not verify, and why. A skipped check is not a pass.
- Never weaken a test, a lint rule or a gate to make it pass. Fix the cause, or report it.
- Do not claim a bug is fixed from reasoning alone. Reproduce it first, then show it gone.

## Counterweight
Match the effort to the risk. A typo in prose needs no app launch, and a one-line doc change does not justify a slow e2e run.

## Smells
"Should work now", a report with no command output, a test changed in the same commit to accept the new result with no reason given, "all tests pass" when no test covers the change.
