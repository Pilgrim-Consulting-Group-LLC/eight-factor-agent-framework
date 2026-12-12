# Lint Stub: 8FA-UX-18 — Breakpoint mixins only

> Rule: 8FA-UX-18
> Tool: Stylelint
> Severity: error
> Scope: All `.scss` files outside `src/styles/_breakpoints.scss`

## Intent

Forbid `@media` at-rules in screen and shared SCSS files. All responsive logic goes through breakpoint mixins (`@include sc-breakpoint-up-md`, etc.).

## Stylelint config

Use `at-rule-disallowed-list`:

```json
{
  "rules": {
    "at-rule-disallowed-list": [
      ["media"],
      {
        "message": "Raw @media forbidden. Use breakpoint mixins (@include sc-breakpoint-*) (8FA-UX-18)"
      }
    ]
  },
  "overrides": [{
    "files": ["src/styles/_breakpoints.scss"],
    "rules": {
      "at-rule-disallowed-list": null
    }
  }]
}
```

## Test cases

| Case | Input | Expected |
|---|---|---|
| Breakpoint mixin | `@include sc-breakpoint-up-md { … }` | No error |
| Raw @media | `@media (min-width: 768px) { … }` | Error |
| Raw @media in breakpoints file | Same in `_breakpoints.scss` | No error (allow-listed) |
| @media print | `@media print { … }` | Error (no print-mixin yet; if needed, add `sc-print` mixin) |

## Edge case: @media print

`@media print` and `@media (prefers-reduced-motion)` are sometimes legitimately needed and not represented by current mixins. Two options:

- **(Preferred)** Author `sc-print`, `sc-reduced-motion` mixins in `_breakpoints.scss` and require their use.
- **(Acceptable)** Whitelist these specific media features in the rule config.

Author the mixins. The whole point is to keep the at-rule out of screen code.

## False-positive risk

Very low. The rule is exact-match.

## Wiring

1. Update `.stylelintrc.json` with the at-rule-disallowed-list rule.
2. Add file overrides for the breakpoints definition file.
3. Run against codebase. Migrate any raw `@media` in screens to mixin usage. Author missing mixins as needed.
