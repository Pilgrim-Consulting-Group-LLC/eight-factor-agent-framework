# Lint Stub: 8FA-UX-13 — Table primitive only

> Rule: 8FA-UX-13
> Tool: Custom Angular template lint OR Semgrep
> Severity: error
> Scope: `src/app/features/**/*.html`, `src/app/shared/**/*.html`

## Intent

Forbid raw `<table>`, `<thead>`, `<tbody>`, `<tr>`, `<td>`, `<th>` elements in screen templates. All tabular data goes through `<p-table>` (or the active domain's table primitive).

## Semgrep rule

```yaml
rules:
  - id: 8fa-ux-13-no-raw-table
    message: "Raw <table> elements forbidden. Use <p-table> primitive (8FA-UX-13)"
    languages: [html]
    severity: ERROR
    pattern-either:
      - pattern: "<table>...</table>"
      - pattern: "<table $...>...</table>"
    paths:
      include:
        - "src/app/features/**/*.html"
        - "src/app/shared/**/*.html"
      exclude:
        - "src/app/skill-examples/**"
        - "**/*.spec.ts"
```

(Verify Semgrep HTML pattern syntax against current Semgrep version.)

## Test cases

| Case | Input | Expected |
|---|---|---|
| p-table | `<p-table [value]="rows">…</p-table>` | No error |
| Raw table | `<table><tr><td>…</td></tr></table>` | Error |
| Nested raw table inside p-table content | `<p-table>...<table>...</table>...</p-table>` | Error (rare; flag) |

## False-positive risk

Very low. Raw `<table>` in modern Angular feature code is virtually always a violation.

## Allow-listed paths

- Skill examples (`src/app/skill-examples/**`) — kept as-is for documentation.
- Markdown-rendered content from CMS or markdown loaders — not currently in scope.

## Implementation effort

~1 hour to author and validate the Semgrep rule.

## Wiring

1. Place at `.cursor/standards-checks/rules/8fa-ux/8fa-ux-13.yaml`.
2. Run via `bash .cursor/standards-checks/run.sh --ruleset 8fa-ux`.
3. CI integration: post-typecheck gate.
