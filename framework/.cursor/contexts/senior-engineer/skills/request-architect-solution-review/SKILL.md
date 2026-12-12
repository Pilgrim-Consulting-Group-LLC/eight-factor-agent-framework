# Skill: Review solution by architect

Generate a prompt the user can paste into an Architect-loaded session to get an architecture review of the implemented solution — boundary conformance, pattern consistency, and design quality.

## Activation

- "get architect to review my solution"
- "request architecture review"
- "review solution by architect"

## Inputs

Gather from the current session and project folder:

1. **Unit file path** — the `{PREFIX}-NN-*.md` file
2. **Completion report path** — the completion report documenting what changed
3. **Project folder** — the parent directory containing `project-background.md`, `project-plan.md`, and `units-of-work/`
4. **Changed files** — list of files modified or created during implementation
5. **Design decisions** — any non-obvious choices made during implementation (patterns, trade-offs, alternatives rejected)

## Steps

1. Identify the unit file, completion report, and the set of changed files.
2. Summarize the implementation approach and any design decisions.
3. Note any areas where the engineer deviated from existing patterns or created new patterns.
4. Assemble the prompt using the template below.
5. Present the prompt in a fenced code block so the user can copy it.

## Output — prompt template

Generate the following, replacing all `{placeholders}` with actual values:

~~~markdown
Load architect.

## Architecture review request — {UNIT-ID}

**Unit file:** `{path/to/unit-file.md}`
**Completion report:** `{path/to/completion-report.md}`
**Project folder:** `{path/to/project-folder/}`

### Context

{3–5 sentence summary of what was implemented, the approach taken, and any significant design choices.}

### Changed files

| Path | Change type |
|------|-------------|
| `{path}` | {new / modified / deleted} |

### Implementation approach

{Description of the patterns used, how they relate to existing codebase patterns, and any trade-offs made. Note whether new patterns were introduced or existing ones were extended.}

### Design decisions and alternatives

{List of non-obvious choices. For each, note what was chosen, what was rejected, and why. "None — straightforward implementation following existing patterns" if applicable.}

### Areas of uncertainty

{Anything the engineer is unsure about: boundary placement, pattern fit, naming, abstraction level, or potential over-engineering. "None" if confident.}

### What Architect should review

- Verify the implementation respects architecture boundaries (no backend logic in frontend, no cross-layer leaking)
- Assess whether new patterns are justified or if existing patterns should have been used
- Check dependency direction — dependencies should point inward per ARCHITECTURE-BOUNDARIES.md
- Evaluate sizing and isolation — could this have been smaller, or is it properly scoped?
- Flag any over-engineering or under-engineering concerns (8FA-SA-01 / 8FA-SOLID-01)
- Confirm the solution is reviewable and mergeable independently

### Files to read

1. `{path/to/unit-file.md}`
2. `{path/to/completion-report.md}`
3. `{path/to/project-folder/project-background.md}`
4. Key changed files (listed above) — read as needed for architecture assessment
~~~
