# Lint Stub: 8FA-UX-21 — No string-literal routerLink

> Rule: 8FA-UX-21
> Tool: Custom Angular template lint OR Semgrep
> Severity: error
> Scope: `src/app/features/**/*.html`, `src/app/shared/**/*.html`

## Intent

`routerLink` (and `[routerLink]`) attribute values must be a binding to a typed route helper or constant — not a string literal.

## Semgrep rule

```yaml
rules:
  - id: 8fa-ux-21-no-literal-routerlink
    message: "Use typed route helper instead of string literal (8FA-UX-21)"
    languages: [html]
    severity: ERROR
    pattern-either:
      - pattern-regex: 'routerLink="/[^"]*"'
      - pattern-regex: '\[routerLink\]="''/[^'']*''"'
    paths:
      include:
        - "src/app/features/**/*.html"
        - "src/app/shared/**/*.html"
```

## Test cases

| Case | Input | Expected |
|---|---|---|
| Typed helper | `[routerLink]="routes.approvals.detail(id)"` | No error |
| Constant array | `[routerLink]="approvalRoutes.detail(id)"` | No error |
| String literal (unbracketed) | `routerLink="/approvals/123"` | Error |
| String literal in expression | `[routerLink]="'/approvals/123'"` | Error |
| Relative empty | `[routerLink]="['../']"` | No error (relative navigation pattern; common and acceptable) |

## False-positive risk

Low. The rule targets absolute path string literals, which are virtually always wrong.

## Allow-listed exceptions

- Relative navigation arrays (`['../']`, `['./detail']`) are acceptable in detail screens that need to navigate relative to the current route.

If the regex catches relative navigation, refine to specifically target leading `/`.

## Wiring

1. Place at `.cursor/standards-checks/rules/8fa-ux/8fa-ux-21.yaml`.
2. Run via `8fa-ux` ruleset.
3. Migrate existing string-literal routerLinks to typed helpers as a pre-condition for enabling.
