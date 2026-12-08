# Scope — Small, Single-Purpose Changes

One change does one thing, and is small enough to review in one sitting.

## Rules for agents
- Do what was asked. Do not add features, refactors or renames nobody requested — `../principles/yagni.md`.
- Put a refactor, a mass reformat and a behaviour change in separate commits, so each can be reviewed alone.
- When you find a real problem outside the task, report it with its location. Do not fix it in the same change unless asked.
- Prefer several small pull requests to one large one. A reviewer must be able to follow the diff in one pass; as a guide, about 400 changed lines, not counting generated or vendored files.
- Touch only the files the task needs. Do not reorganise a module on the way past.
- Leave the build passing after every commit.

## Counterweight
A change that must land as one unit stays together, even when large: a schema and the code that reads it, or a rename across every caller. Splitting it breaks the build in between.

## Smells
"While I was there…", a pull request title with "and" in it, whitespace mixed with logic in one diff, unrelated files in a change, a refactor hidden inside a bug fix.
