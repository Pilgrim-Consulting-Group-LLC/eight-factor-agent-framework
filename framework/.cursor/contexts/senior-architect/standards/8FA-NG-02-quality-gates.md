# 8FA-NG-02 — Quality gates (TypeScript strict, lint, format, exhaustive switches)

**Stack:** TypeScript 5.x + Prettier 3 + ESLint with `@angular-eslint`
**Evidence:** `tsconfig.json`, `.eslintrc.json` / `eslint.config.js`, `.prettierrc`, `package.json` scripts
**Enforcement:** `automated:eslint` + `automated:tsc` + CI gate

## Intent

Define the mechanical, run-locally-and-in-CI quality gates the Engineer must pass before declaring an Angular WU complete. TypeScript strict mode catches most defects; Prettier handles formatting; ESLint with `@angular-eslint` and `@angular-eslint/template` encodes Angular-specific rules that TypeScript alone cannot catch.

## Rules

1. **TypeScript strict mode is non-negotiable.**
   ```jsonc
   // tsconfig.json
   {
     "compilerOptions": {
       "strict": true,
       "noUncheckedIndexedAccess": true,
       "noImplicitOverride": true,
       "noFallthroughCasesInSwitch": true,
       "noPropertyAccessFromIndexSignature": true,
       "exactOptionalPropertyTypes": true
     },
     "angularCompilerOptions": {
       "strictTemplates": true,
       "strictInputAccessModifiers": true,
       "strictInjectionParameters": true
     }
   }
   ```
2. **`strictTemplates` is mandatory.** Catches type errors in templates that TypeScript proper does not see. New `// @ts-ignore` or template `$any()` casts require an Architect sign-off and a tracked refactor ticket.
3. **`as any` is forbidden in committed code.** If a typed-API response shape is wrong, fix it at the API boundary or DTO definition — not in a component file with a cast. Each existing `as any` is a tracked refactor blocker.
4. **`npm run typecheck` MUST pass before completion.** Zero errors. New `// @ts-ignore` / `// @ts-expect-error` requires a paired comment justifying it AND an issue link of the form `// TODO(NG-1234): fix typing of Foo`.
5. **`npm run format -- --check` MUST pass before completion.** Engineer runs `npm run format` to auto-fix, then `--check` to verify.
6. **`npm run lint` MUST pass before completion.** ESLint config includes:
   - `@angular-eslint/recommended`
   - `@angular-eslint/template/recommended`
   - `@typescript-eslint/recommended`
   - `@typescript-eslint/recommended-requiring-type-checking`
   - `eslint-plugin-rxjs` for RxJS hygiene
   `--max-warnings=0` in CI. New `eslint-disable` comments require a paired `// reason: …` comment AND an issue link.
7. **No inline imports.** Every `import` statement is at the top of the module. The single allowed exception is the `loadChildren: () => import('...')` pattern at route definition for lazy loading.
8. **Exhaustive switches over discriminated unions.** Switches over a discriminated union or string-literal union MUST end with an exhaustiveness check:
   ```ts
   switch (event.kind) {
     case 'click': return this.handleClick(event);
     case 'submit': return this.handleSubmit(event);
     default: {
       const _exhaustive: never = event;
       throw new Error(`Unhandled event kind: ${(event as { kind: string }).kind}`);
     }
   }
   ```
9. **No `console.log` in committed code.** Use the project's `LoggerService` (8FA-NG-08). `console.warn` / `console.error` only for genuine warn-or-error situations.
10. **Prefer `import type` for type-only imports.** Reduces bundle weight and clarifies intent. ESLint rule `@typescript-eslint/consistent-type-imports` enforced.
11. **No bare TODO / FIXME.** Required format: `// TODO(NG-1234): description` linked to a tracked ticket. ESLint custom rule fails CI on bare TODOs.
12. **Required `@angular-eslint` rules (non-negotiable):**
    - `@angular-eslint/use-injectable-provided-in` — services must declare `providedIn`.
    - `@angular-eslint/component-class-suffix`, `directive-class-suffix`, `pipe-prefix`, `component-selector` (kebab-case + project prefix).
    - `@angular-eslint/no-empty-lifecycle-method` — empty lifecycle methods removed.
    - `@angular-eslint/prefer-standalone` — new code must be standalone.
    - `@angular-eslint/no-input-rename`, `no-output-rename`, `no-output-on-prefix`.
    - `@angular-eslint/template/no-any` — `$any()` is forbidden in templates without a paired refactor ticket.
    - `@angular-eslint/template/use-track-by-function` — `@for` MUST have a `track` expression.
    - `@angular-eslint/template/no-call-expression` — no method calls in templates beyond getters and pipes.
    - `@angular-eslint/template/cyclomatic-complexity` — set to 5; templates that exceed it must extract logic.
13. **Required RxJS lint rules:**
    - `rxjs/no-unsafe-takeuntil` — `takeUntil` only at end of pipe.
    - `rxjs/no-nested-subscribe` — never `.subscribe()` inside `.subscribe()`.
    - `rxjs/no-ignored-subscription` — every subscription captured for cleanup or uses `takeUntilDestroyed()`.
    - `rxjs/finnish` — observable variables suffixed with `$`.

## Design guardrails

1. **Compile-time over runtime.** Prefer Zod / DTO classes parsing at the boundary (8FA-NG-04) + plain TypeScript types inside the slice over runtime type guards scattered through component code.
2. **No `as` casts at module boundaries.** If you find yourself reaching for `as Foo`, the upstream type is wrong — fix it there.

## Verification

- `npm run typecheck` exits 0.
- `npm run format -- --check` exits 0.
- `npm run lint` exits 0 with `--max-warnings=0`.
- `rg "\\bas any\\b" src/app` returns 0 hits.
- `rg "\\\$any\\(" src/app/**/*.html` returns 0 hits.
- `rg "console\\.log" src/app` returns 0 hits.
- `rg "//\\s*(TODO|FIXME)[^(]" src/app` returns 0 hits.

## Companions

8FA-NG-01, 8FA-NG-12 (AI-friendliness), 8FA-NODE-02, 8FA-AI-01.

## Owner persona

Senior Engineer (runs the gates) + Senior Standards Process Engineer (authors mechanical ESLint rules).
