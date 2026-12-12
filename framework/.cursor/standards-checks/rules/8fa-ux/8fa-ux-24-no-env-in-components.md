# Lint Stub: 8FA-UX-24 — No environment branching in components

> Rule: 8FA-UX-24
> Tool: ESLint (no-restricted-imports + custom rule)
> Severity: error
> Scope: `src/app/features/**/*.component.ts`, `src/app/shared/**/*.component.ts`

## Intent

Components MUST NOT import `environment` directly. Environment-driven service selection happens at the provider level (`src/app/core/stubs/providers.ts`), not in component code.

## ESLint config — primary rule

```json
{
  "overrides": [{
    "files": [
      "src/app/features/**/*.component.ts",
      "src/app/shared/**/*.component.ts"
    ],
    "rules": {
      "no-restricted-imports": ["error", {
        "patterns": [{
          "group": ["**/environments/environment*", "src/environments/*"],
          "message": "Components must not import environment directly. Use a provider-injected service (8FA-UX-24)."
        }]
      }]
    }
  }]
}
```

## Test cases

| Case | Input | Expected |
|---|---|---|
| Service injection | `private readonly api = inject(ApiService);` | No error |
| Environment import in component | `import { environment } from 'src/environments/environment';` | Error |
| Environment import in provider | Same import in `src/app/core/stubs/providers.ts` | No error (out of scope) |
| Environment import in service | Same in `*.real.service.ts` | No error (out of scope; services are allowed) |

## False-positive risk

Very low.

## Companion check (out of scope for this stub but worth noting)

A separate rule could verify that for every service interface in `src/app/core/services/`, both a `.stub.service.ts` and a `.real.service.ts` (or unsuffixed) implementation exist, and that providers wire them correctly. That is a build-time check rather than a lint check — defer to a separate WU.

## Wiring

1. Add the override block to `.eslintrc.json`.
2. Migrate any existing component-level environment imports to provider-level configuration.
3. Enable the rule as `error`.
