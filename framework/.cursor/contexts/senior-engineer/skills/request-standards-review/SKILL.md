# Skill: Request standards review by architect

Generate a prompt the user can paste into an Architect-loaded session to validate 8FA-* standards selection and coding standards matrices for a completed unit.

## Activation

- "request standards review"
- "get architect to check my standards"
- "validate standards selection"

## Inputs

Gather from the current session and project folder:

1. **Unit file path** — the `{PREFIX}-NN-*.md` file with its coding standards matrix
2. **Completion report path** — the completion report (if written)
3. **Project folder** — the parent directory containing `project-background.md`, `project-plan.md`, and `units-of-work/`
4. **Paths touched** — backend, frontend, scripts, or other directories modified
5. **8FA-* IDs applied** — from the unit's coding standards matrix and completion report

## Steps

1. Identify the unit file and the paths/stacks touched during implementation.
2. Extract the current coding standards matrix from the unit file.
3. Note any standards the engineer was unsure about or flagged as possibly missing.
4. Assemble the prompt using the template below.
5. Present the prompt in a fenced code block so the user can copy it.

## Output — prompt template

Generate the following, replacing all `{placeholders}` with actual values:

~~~markdown
Load architect.

## Standards review request — {UNIT-ID}

**Unit file:** `{path/to/unit-file.md}`
**Completion report:** `{path/to/completion-report.md}` (if written)
**Project folder:** `{path/to/project-folder/}`

### Context

{2–3 sentence summary of what the unit implements and which layers it touches.}

### Stacks and paths touched

| Stack | Paths |
|-------|-------|
| Server (Node 24 + tRPC + Drizzle) | `{src/server/... or "not touched"}` |
| Drizzle schema / migrations | `{src/server/db/schema/... + drizzle migrations or "not touched"}` |
| Client (React 19 + Vite 7) | `{src/client/... or "not touched"}` |
| LLM call sites | `{paths or "not touched"}` |
| Integrations / webhooks / agents / cron | `{paths or "not touched"}` |
| Scripts / tools | `{paths or "not touched"}` |
| Config / deploy | `{paths or "not touched"}` |

### Current 8FA-* standards applied

{List of 8FA-* IDs from the coding standards matrix, one per line with the "How this unit satisfies it" note.}

### Engineering concerns

{Any standards the engineer was unsure about, thought might be missing, or flagged in the "Standards feedback" section of the completion report. "None" if everything felt well-covered.}

### What Architect should do

- Review the coding standards matrix in the unit file for completeness
- Validate that all applicable 8FA-* IDs are present given the stacks and paths touched
- Flag any missing standards, misapplied standards, or boundary violations
- Confirm the unit stays within its declared layer(s) and respects dependency direction

### Files to read

1. `{path/to/unit-file.md}`
2. `{path/to/completion-report.md}` (if written)
3. `{path/to/project-folder/project-background.md}`
~~~
