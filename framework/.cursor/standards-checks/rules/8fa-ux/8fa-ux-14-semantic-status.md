# Lint Stub: 8FA-UX-14 — Semantic tokens on status indicators

> Rule: 8FA-UX-14
> Tool: Semgrep
> Severity: error (direct color tokens on badges/tags); warning (template ternaries mapping status to color)
> Scope: `src/app/features/**/*.html`, `src/app/features/**/*.scss`

## Intent

1. **Sub-rule A:** `<p-tag>`, `<p-badge>`, and any element with status semantics MUST use semantic tokens (`--sc-success`, `--sc-warning`, `--sc-critical`, `--sc-info`, `--sc-neutral`) — never direct color tokens (`--sc-green`, `--sc-red`, etc.).

2. **Sub-rule B:** Template-level ternaries that map status string to color severity are forbidden. The mapping must live in component code as a single record/object.

## Sub-rule A — Semgrep rule

```yaml
rules:
  - id: 8fa-ux-14-no-direct-color-on-status
    message: "Status indicators must use semantic tokens (--sc-success, --sc-warning, --sc-critical, --sc-info, --sc-neutral). Direct color tokens forbidden (8FA-UX-14)"
    languages: [scss, css]
    severity: ERROR
    # Match SCSS files referencing direct color tokens within selectors that look like status indicators
    pattern-regex: '\.(badge|tag|status|chip|pill)[^{]*\{[^}]*var\(--sc-(red|green|blue|amber|orange|yellow|purple|pink|gray|grey)[-\w]*\)'
    paths:
      include:
        - "src/app/features/**/*.scss"
        - "src/app/shared/**/*.scss"
```

## Sub-rule B — Semgrep rule

```yaml
rules:
  - id: 8fa-ux-14-no-template-status-ternary
    message: "Map status to severity in component code, not template (8FA-UX-14)"
    languages: [html]
    severity: WARNING
    # Heuristic: detect [severity]="x === 'foo' ? 'success' : 'danger'" patterns
    pattern-regex: '\[severity\]="[^"]*\?[^"]*:[^"]*"'
    paths:
      include:
        - "src/app/features/**/*.html"
        - "src/app/shared/**/*.html"
```

## Test cases

### Sub-rule A

| Case | Input | Expected |
|---|---|---|
| Semantic token | `.sc-status-badge { background: var(--sc-warning); }` | No error |
| Direct token | `.sc-status-badge { background: var(--sc-amber-600); }` | Error |
| Direct token in non-status selector | `.sc-button-primary { background: var(--sc-blue-600); }` | No error (not a status selector) |

### Sub-rule B

| Case | Input | Expected |
|---|---|---|
| Static severity | `<p-tag severity="success">` | No error |
| Field reference | `<p-tag [severity]="row.severity">` | No error |
| Template ternary | `<p-tag [severity]="row.status === 'approved' ? 'success' : 'danger'">` | Warning |
| Pipe-mapped | `<p-tag [severity]="row.status \| statusToSeverity">` | No error |

## False-positive risk

**Sub-rule A:** Medium. Selectors named `.tag` or `.status` may legitimately be non-status decorations. Run as warning until tuned, then promote to error.

**Sub-rule B:** Medium. Some legitimate ternaries may be flagged. Allow inline suppression: `<!-- 8fa-ux-14-allow: <reason> -->`.

## Wiring

1. Place rules at `.cursor/standards-checks/rules/8fa-ux/8fa-ux-14.yaml`.
2. Run as part of `8fa-ux` ruleset.
3. Tune false-positive rate over 1-2 sprints, then promote sub-rule A from warning to error.
