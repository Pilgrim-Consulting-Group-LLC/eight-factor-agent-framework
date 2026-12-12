# Lint Stub: 8FA-UX-03 — No template-driven forms

> Rule: 8FA-UX-03
> Tool: ESLint + Semgrep
> Severity: error
> Scope: `src/app/features/**/*` and `src/app/shared/**/*` (excluding spec files and the documented filter exception)

## Intent

Reactive forms only. Forbid template-driven form constructs:

1. `[(ngModel)]` two-way binding (with documented filter exception via inline marker).
2. `FormsModule` import in any screen or shared module.
3. `ngForm` directive in templates.

## Sub-rule A — Forbid `FormsModule` import

ESLint rule using `no-restricted-imports`:

```json
{
  "rules": {
    "no-restricted-imports": ["error", {
      "patterns": [{
        "group": ["@angular/forms"],
        "importNames": ["FormsModule"],
        "message": "FormsModule is forbidden. Use ReactiveFormsModule (8FA-UX-03)."
      }]
    }]
  }
}
```

Scope this rule to feature/shared via overrides:

```json
{
  "overrides": [{
    "files": ["src/app/features/**/*.ts", "src/app/shared/**/*.ts"],
    "excludedFiles": ["**/*.spec.ts"],
    "rules": {
      "no-restricted-imports": "error"
    }
  }]
}
```

## Sub-rule B — Forbid `[(ngModel)]` in templates

Semgrep rule (templates):

```yaml
rules:
  - id: 8fa-ux-03-no-ngmodel-two-way
    message: "Template-driven [(ngModel)] forbidden. Use ReactiveFormsModule (8FA-UX-03). Filter exception requires inline marker comment."
    languages: [html]
    severity: ERROR
    pattern: |
      [(ngModel)]="$EXPR"
    paths:
      include:
        - "src/app/features/**/*.html"
        - "src/app/shared/**/*.html"
```

### Filter exception handling

Allow inline suppression for ephemeral filter inputs:

```html
<!-- 8FA-UX-03 exception: ephemeral filter -->
<input [ngModel]="filterText" (ngModelChange)="onFilter($event)" />
```

The Semgrep rule pattern targets two-way `[(ngModel)]`. One-way `[ngModel]` + `(ngModelChange)` is allowed because it is functionally equivalent to a signal binding and does not introduce template-driven form lifecycle. **However**, even this should be inside the marker comment for traceability.

## Test cases

| Case | Input | Expected |
|---|---|---|
| Reactive form | `<input formControlName="firstName" />` | No error |
| Two-way ngModel | `<input [(ngModel)]="value" />` | Error |
| One-way ngModel | `<input [ngModel]="filter" (ngModelChange)="setFilter($event)" />` | No error (one-way pattern) |
| FormsModule import | `import { FormsModule } from '@angular/forms';` in feature | Error |
| FormsModule in spec | Same import in `*.spec.ts` | No error |

## False-positive risk

Low. `[(ngModel)]` is unambiguous. The one-way exception is intentional.

## Wiring

1. Update root `.eslintrc.json` with the override block.
2. Place Semgrep rule at `.cursor/standards-checks/rules/8fa-ux/8fa-ux-03.yaml`.
3. Run against current codebase. Migrate any existing `[(ngModel)]` to reactive-forms or document with the exception marker.
