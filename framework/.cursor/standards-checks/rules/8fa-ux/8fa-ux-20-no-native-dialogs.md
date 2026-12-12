# Lint Stub: 8FA-UX-20 — No native confirm/alert/prompt

> Rule: 8FA-UX-20
> Tool: ESLint
> Severity: error
> Scope: All TypeScript files in screen/shared paths.

## Intent

Forbid `window.confirm()`, `window.alert()`, `window.prompt()`, and their unprefixed equivalents. All confirmations route through the active domain's `ConfirmationService`. All alerts route through `MessageService` (toast).

## ESLint config

Use `no-restricted-globals` and `no-restricted-syntax`:

```json
{
  "rules": {
    "no-restricted-globals": ["error",
      { "name": "confirm", "message": "Use ConfirmationService (8FA-UX-20)" },
      { "name": "alert", "message": "Use MessageService toast (8FA-UX-20)" },
      { "name": "prompt", "message": "Use a domain modal/form (8FA-UX-20)" }
    ],
    "no-restricted-syntax": ["error",
      {
        "selector": "MemberExpression[object.name='window'][property.name='confirm']",
        "message": "Use ConfirmationService (8FA-UX-20)"
      },
      {
        "selector": "MemberExpression[object.name='window'][property.name='alert']",
        "message": "Use MessageService toast (8FA-UX-20)"
      },
      {
        "selector": "MemberExpression[object.name='window'][property.name='prompt']",
        "message": "Use a domain modal (8FA-UX-20)"
      }
    ]
  }
}
```

## Test cases

| Case | Input | Expected |
|---|---|---|
| ConfirmationService | `this.confirmation.confirm({...})` | No error |
| `confirm()` | `if (confirm('Delete?')) { … }` | Error |
| `window.confirm()` | `if (window.confirm('Delete?')) { … }` | Error |
| `alert()` | `alert('Saved')` | Error |
| `window.alert()` | `window.alert('Saved')` | Error |

## False-positive risk

Zero. Native dialogs are unambiguously forbidden.

## Wiring

Add to `.eslintrc.json` under root rules. Already-violating code (if any) should be migrated as a pre-condition for enabling the rule as `error`.
