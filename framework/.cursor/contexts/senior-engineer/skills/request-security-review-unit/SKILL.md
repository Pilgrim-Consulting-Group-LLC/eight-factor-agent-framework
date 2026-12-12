# Skill: Request Security review of this work unit

Generate a prompt the user can paste into a Security Manager-loaded session to trigger a security audit for a single completed unit.

## Activation

- "request security review of this unit"
- "hand off to security"
- "get security sign-off"

## Inputs

Gather from the current session and project folder:

1. **Unit file path** — the `{PREFIX}-NN-*.md` file that was just implemented
2. **Completion report path** — the completion report for this unit (including its Security review section)
3. **Project folder** — the parent directory containing `project-background.md`, `security-plan.md` (if exists), and `units-of-work/`
4. **8FA-SEC-* IDs applied** — from the completion report or the unit's security standards matrix
5. **Risk surface notes** — from the completion report's Security review section

## Steps

1. Identify the unit file path and completion report path from the current work.
2. Check whether a `security-plan.md` exists in the project folder.
3. Extract the risk surface, trust boundaries, and 8FA-SEC-* IDs from the completion report.
4. Assemble the prompt using the template below.
5. Present the prompt in a fenced code block so the user can copy it.

## Output — prompt template

Generate the following, replacing all `{placeholders}` with actual values:

~~~markdown
Load security.

## Security review request — {UNIT-ID}

**Unit file:** `{path/to/unit-file.md}`
**Completion report:** `{path/to/completion-report.md}`
**Project folder:** `{path/to/project-folder/}`

### Context

{2–3 sentence summary of what the unit implemented, emphasizing any security-relevant changes: new routes, auth changes, data handling, dependencies, config, or browser-facing behavior.}

### Risk surface identified by engineering

- **Entry points touched:** {routes, controllers, middleware, webhooks, jobs, browser surfaces, or proxies}
- **Trust boundary:** {what is trusted vs untrusted in this change}
- **Data sensitivity:** {PII, financial, credentials, tenant-scoped data — or "none"}

### 8FA-SEC-* standards applied during implementation

{List of 8FA-SEC-* IDs the engineer cited, one per line with a short note on how it was addressed.}

### Mitigations already in place

{Summary of security controls implemented — pulled from the completion report's Security review section.}

### Residual risk noted by engineering

{Any risks the engineer flagged as unresolved or accepted, or "none identified".}

### What Security should do

- Review the unit file and completion report for security posture
- Fill / validate the security standards matrix in the unit file
- Assess whether the risk surface is fully covered by the cited 8FA-SEC-* standards
- Flag missing mitigations, uncovered threat surfaces, or standards that should apply but weren't cited
- Provide sign-off or conditions for approval

### Files to read

1. `{path/to/unit-file.md}`
2. `{path/to/completion-report.md}`
3. `{path/to/project-folder/security-plan.md}` (if it exists)
4. `{path/to/project-folder/project-background.md}`
~~~
