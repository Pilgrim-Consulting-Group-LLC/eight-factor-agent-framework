# Skill: Request QA review of this work unit

Generate a prompt the user can paste into a QA-loaded session to trigger a unit-of-work audit for a single completed unit.

## Activation

- "request QA review of this unit"
- "hand off to QA"
- "get QA sign-off"

## Inputs

Gather from the current session and project folder:

1. **Unit file path** — the `{PREFIX}-NN-*.md` file that was just implemented
2. **Completion report path** — the completion report for this unit (if written)
3. **Project folder** — the parent directory containing `project-background.md`, `quality-plan.md` (if exists), and `units-of-work/`
4. **8FA-* IDs applied** — from the completion report or the unit's standards matrices

## Steps

1. Identify the unit file path and completion report path from the current work.
2. Check whether a `quality-plan.md` exists in the project folder.
3. Assemble the prompt using the template below.
4. Present the prompt in a fenced code block so the user can copy it.

## Output — prompt template

Generate the following, replacing all `{placeholders}` with actual values:

~~~markdown
Load QA.

## QA review request — {UNIT-ID}

**Unit file:** `{path/to/unit-file.md}`
**Completion report:** `{path/to/completion-report.md}`
**Project folder:** `{path/to/project-folder/}`

### Context

{2–3 sentence summary of what the unit implemented and what changed.}

### Standards applied during implementation

{List of 8FA-* IDs applied, one per line with a short note.}

### Verification already performed

{Summary of commands run, smoke tests, CI results — pulled from the completion report.}

### What QA should focus on

- Fill / validate the quality standards matrix in the unit file
- Assess whether acceptance criteria are measurable and covered
- Flag missing test layers, edge cases, or evidence gaps
- Note any risks or follow-ups from a quality perspective

### Files to read

1. `{path/to/unit-file.md}`
2. `{path/to/completion-report.md}`
3. `{path/to/project-folder/quality-plan.md}` (if it exists)
4. `{path/to/project-folder/project-background.md}`
~~~
