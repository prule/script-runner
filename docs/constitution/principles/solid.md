# SOLID

Five object-oriented design rules. S, O and D have their own files: `srp.md`, `open-closed.md`, `dependency-inversion.md`. This file holds L and I.

- **L — Liskov Substitution**: a subtype must work wherever its base type is expected. No strengthened preconditions, weakened postconditions, or `NotImplementedError` overrides.
- **I — Interface Segregation**: many small, client-specific interfaces beat one fat one. Callers must not depend on methods they never call.

## Rules for agents
- Before adding a method to an existing class, check whether it belongs to a different responsibility.
- Never make a subclass that throws on an inherited method. Use composition or a narrower interface instead.
- Split an interface as soon as one implementer has to stub out members.

## Counterweight
Do not split an interface that has one caller and one implementer. Segregation answers a caller that needs less, not a guess that one will.

## Smells
`if isinstance(x, ...)` chains, subclasses that override everything, interfaces with 10+ members, modules imported by everything.
