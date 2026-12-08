# Environment Notes

Facts about the machines these projects are built on, and tool facts that will date. The rules elsewhere stay true when these change; this file is the one place to update.

## The dev VM
- **SonarQube** runs on the dev VM, at `localhost:9000` from there. `sonar-check` scans the current repo against it, using the token in `~/.config/sonar/token`. CI cannot reach the VM, so static analysis runs locally, not in CI.
- The server is the **Community edition**. It has no analyser for some languages (Swift among them). Check `/api/languages/list` before adding a `sonar-project.properties` to a repo in a new language. If the language is missing, skip the gate and record it (`quality-gates.md`).

## Tool facts that date
- **GitHub's macOS runners cost about ten times as much per minute as Linux runners**, which is why no CI job runs on a macOS runner and macOS checks run locally (`quality-gates.md`). Revisit if that gap narrows.
- **typescript-eslint cannot parse TypeScript 7**, which is why TypeScript is linted with oxlint (`quality-gates.md`). Remove this when typescript-eslint supports TypeScript 7, then decide whether oxlint stays.

## Rules for agents
- Put a fact here when it depends on a machine, a server, a product edition or a tool version. Put the rule it supports in the file that owns the rule, and link here for the reason.
- Check a fact before acting on it, e.g. that the server is up and has the analyser, and say so if it no longer holds.
- Give each tool fact the condition that would end it, so the next reader knows when to remove it.

## Deviate when
A project runs somewhere else, such as a different machine or a hosted SonarQube. Record its own environment in its `CLAUDE.md`; this file describes the shared default.

## Smells
A host name, path or version number in a rule file, a "cannot" about a tool nobody has rechecked, a tool fact with no condition for removing it.
