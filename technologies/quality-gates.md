# Quality Gates

The checks every change passes before review, in any stack. Each gate is a role; the stack supplies the tool. A check nothing runs is not a check — `../principles/fail-fast.md`.

| Gate | Every stack must have | TypeScript | Kotlin / JVM |
|---|---|---|---|
| Format | One pinned formatter, applied on commit — `formatting.md` | Prettier | ktfmt via Spotless |
| Lint | Correctness rules as errors, no layout rules | **oxlint**: `correctness` + React hooks | **detekt** |
| Types | The strictest checking the language offers | `tsc --noEmit` | the compiler |
| Tests + coverage | Tests, plus a machine-readable coverage report | Vitest `--coverage`, lcov | JUnit 5, JaCoCo XML |
| Static analysis | **SonarQube**, where it has an analyser for the language | `sonar-project.properties` | the same |
| Dependencies | **Renovate**, exact pins | the same | the same |

## Rules for agents
- **A stack not in the table fills the same rows** with that language's standard tools, e.g. Swift: swift-format, the compiler, Swift Testing with an lcov export. Name each tool in the project's `CLAUDE.md`. Choosing a tool needs no ADR; skipping a gate does.
- CI runs format, lint, typecheck and tests on every pull request. The project's `CLAUDE.md` lists the same commands as its done-check. **No job runs on a macOS runner** (see *Deviate when*).
- Run static analysis last, after the coverage run, so it reads fresh coverage (server details: `environment.md`). Give each repo a root `sonar-project.properties` naming sources, tests and coverage report, and run the first scan on the base branch to set the baseline.
- Keep lint to correctness (layout is the formatter's), and make each rule an error or turn it off. A warning stays only while its fix is a planned change. Lint TypeScript with oxlint, not ESLint (`environment.md` says why).
- Never silence a finding (`// NOSONAR`, `oxlint-disable`, `@Suppress`) without a reason on the same line. Fix it instead.
- Keep every pin exact and let Renovate move it: `config:recommended`, Action digests pinned, a short `minimumReleaseAge`.

## Deviate when
Checks that need macOS (an AppKit or SwiftUI build, desktop-only tests, Electron e2e on macOS, a DMG) never run on a GitHub macOS runner: those cost too many Actions minutes (`environment.md`). Keep every check that runs on Linux in CI. Run the macOS ones locally: in a `pre-push` hook when they take under about two minutes, otherwise as a named task in `CLAUDE.md`'s done-check, run before merging. A repo with nothing left for Linux adds no workflow. This default needs no ADR. Check Renovate pull requests out and verify the macOS part locally, because nothing else will.

A repo has no application code (a blog, a docs site): skip coverage and static analysis, and record it. A gate whose tool has no support for the language (SonarQube without an analyser for it) is skipped and recorded the same way. Do not chase a coverage number either — the gate's 80% applies to new code only (`../patterns/testing-strategy.md`).

## Smells
A lint step only on a developer's machine, warnings that never shrink, `NOSONAR` with no reason, coverage at 0% because no report is written, a dependency years behind its pin, a gate that passes because it never ran, a repo marked "not applicable" for a gate its language does have a tool for.
