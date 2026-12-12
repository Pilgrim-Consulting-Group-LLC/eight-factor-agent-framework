# Skill: Request QA review of all work units complete so far

Generate a prompt the user can paste into a QA-loaded session to trigger a multi-unit QA audit across all completed units in a project.

## Activation

- "request QA review of all units"
- "QA audit all completed units"
- "get QA sign-off on the project so far"

## Inputs

Gather from the current session and project folder:

1. **Project folder** — the directory containing `project-background.md`, `quality-plan.md`, `project-plan.md`, and `units-of-work/`
2. **Completed unit files** — all `{PREFIX}-NN-*.md` files with status "Complete" or that have completion reports
3. **Completion reports** — any completion reports written for the completed units
4. **8FA-* IDs applied** — aggregate from all completed units

## Steps

1. Scan the `units-of-work/` directory for completed unit files (check status field or look for matching completion reports).
2. Check whether a `quality-plan.md` exists in the project folder.
3. Summarize the scope of completed work across units.
4. Assemble the prompt using the template below.
5. Present the prompt in a fenced code block so the user can copy it.

## Output — prompt template

Generate the following, replacing all `{placeholders}` with actual values:

~~~markdown
Load QA.

## QA audit request — all completed units for {PROJECT-NAME}

**Project folder:** `{path/to/project-folder/}`
**Units to review:** {PREFIX}-01 through {PREFIX}-NN ({count} units)

### Completed units

| Unit | Title | Completion report |
|------|-------|-------------------|
| {PREFIX}-01 | {title} | `{path or "not yet written"}` |
| {PREFIX}-02 | {title} | `{path or "not yet written"}` |

### Scope summary

{3–5 sentence summary of what the project delivers and what has been completed so far. Note any units still in progress or not yet started.}

### Aggregate standards applied

{Deduplicated list of all 8FA-* IDs applied across completed units, grouped by area (BE, FE, SEC, QS, DATA).}

### What QA should do

- Read each completed unit file and its completion report
- Fill / validate the quality standards matrix in each unit
- Produce a `QA-AUDIT-SUMMARY.md` covering all reviewed units
- Assess test layer coverage, acceptance criteria quality, and evidence gaps
- Flag cross-unit quality risks (shared fixtures, integration boundaries, regression triggers)

### Files to read

1. `{path/to/project-folder/project-background.md}`
2. `{path/to/project-folder/quality-plan.md}` (if it exists)
3. `{path/to/project-folder/project-plan.md}`
4. `{path/to/project-folder/units-of-work/README.md}`
5. Each unit file listed above
6. Each completion report listed above
~~~
