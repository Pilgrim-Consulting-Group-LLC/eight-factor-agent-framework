# Lint Stub: 8FA-UX-01 — OnPush + standalone required

> Rule: 8FA-UX-01
> Tool: ESLint (Angular plugin)
> Severity: error
> Scope: Files matching `src/app/features/**/*.component.ts` and `src/app/shared/**/*.component.ts`

## Intent

Every screen-level and shared component must:

1. Be `standalone: true` (or implicit standalone in Angular 19+).
2. Declare `changeDetection: ChangeDetectionStrategy.OnPush`.

## Existing rules to leverage

- `@angular-eslint/prefer-standalone` — set to `error`.
- `@angular-eslint/use-component-view-encapsulation` — already governs encapsulation; tangential.

## Custom rule needed (no off-the-shelf rule covers OnPush requirement)

```js
// .eslintrc custom rule outline
{
  "rules": {
    "8fa-ux/require-onpush-on-screens": ["error", {
      "include": ["src/app/features/**/*.component.ts", "src/app/shared/**/*.component.ts"],
      "exclude": ["**/*.spec.ts"]
    }]
  }
}
```

### Rule logic

Pseudocode:

```
visit Component decorator
  if file matches include and not exclude:
    locate `changeDetection` property in decorator object
    if missing OR value is not `ChangeDetectionStrategy.OnPush`:
      report: "Screen and shared components must use ChangeDetectionStrategy.OnPush (8FA-UX-01)"
```

## Test cases

| Case | Input | Expected |
|---|---|---|
| Compliant | `@Component({ standalone: true, changeDetection: ChangeDetectionStrategy.OnPush, ... })` | No error |
| Missing OnPush | `@Component({ standalone: true, ... })` | Error |
| Default detection | `@Component({ standalone: true, changeDetection: ChangeDetectionStrategy.Default, ... })` | Error |
| Spec file | Any in `*.spec.ts` | No error |
| Outside scope | `src/app/core/services/foo.service.ts` | No error (not a component) |

## False-positive risk

Low. The rule is structural and does not depend on imports.

## Implementation effort

~2 hours for a competent ESLint rule author. Skeleton at https://eslint.org/docs/latest/extend/custom-rules.

## Wiring

1. Add custom rule to `.eslintrc-rules/8fa-ux/require-onpush-on-screens.js`.
2. Reference in `.eslintrc.json` under `rules`.
3. Run `pnpm eslint` against the codebase to surface existing violations.
4. Author a migration WU for violations before turning rule from `warn` to `error`.
