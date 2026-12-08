# Writing for Agents

Write text that an agent reads and acts on, with no person to catch a misreading, to the writing rules of ASD-STE100 (Simplified Technical English). Use its rules, not its dictionary.

**Applies to:** `CLAUDE.md`, skill and tool descriptions, subagent briefs and prompts, hook output and error messages, the `openspec/config.yaml` context, the "Rules for agents" sections of this constitution, and reports one agent writes for another.

## Rules for agents
- Write one instruction per sentence. Put the condition first: "If the server is down, skip the scan."
- Use the imperative and the active voice. Name the actor: "The pre-push hook runs `./run verify`", not "verification is performed".
- Keep a procedural sentence to 20 words or fewer, and a descriptive one to 25. Split a long sentence; do not chain steps with "and then".
- Use one word for one thing. Do not call the same concept "adapter", "implementation" and "engine". Use the domain term.
- Write "must", "must not" and "may" for rules. "Should" leaves the reader to guess which one you meant.
- Give names, paths and numbers, not "the file", "a few" or "soon".
- When you forbid something, give the alternative: "Never `git add .` in a hook. Re-stage only the staged files."
- To check or rewrite such text, use the `asd-ste100` skill where it is installed. These rules apply without it.

## Counterweight
Do not apply this to text that people weigh: ADRs, READMEs, the rationale in a spec. Nuance carries meaning there, and STE's restricted dictionary would destroy it. Do not rewrite working text only to comply.

## Smells
An "it" with two possible referents, one sentence with two verbs joined by "and", a passive instruction with no actor, one concept under three names, "should" where "must" was meant.
