# 8FA-FE-02 — Frontend quality gates (TypeScript, Prettier, exhaustive switches)

**Stack:** TypeScript 5.9 + Prettier 3 + ESLint (see 8FA-FE-12 for the full lint config) for `src/client/` and `src/shared/`
**Evidence:** `src/tsconfig.json`, `src/package.json` scripts (`pnpm check`, `pnpm format`, `pnpm lint`)

## Intent

Define the mechanical, run-locally-and-in-CI quality gates the Engineer must pass before declaring a frontend WU complete. The gates are intentionally narrow: TypeScript strict mode catches most defects the team cares about; Prettier handles formatting; ESLint (8FA-FE-12) encodes the bespoke rules that TypeScript alone cannot catch.

## Rules

1. **TypeScript strict mode is non-negotiable.** `tsconfig.json` MUST set `"strict": true`. Any file that requires a deliberate type-safety bypass uses `// 8fa-allow-any: <reason>` as the inline marker (grep-able; required for code review). This comment is NOT an ESLint directive — it is a first-class project annotation.
2. **`as any` is forbidden in committed code.** If a Drizzle/MySQL response shape is wrong, fix it in the schema or the tRPC procedure — not in a UI file with a cast. Each existing `as any` in the codebase is a tracked refactor blocker (see 8FA-FE-17). New `as any` in a PR requires an Architect sign-off.
3. **`noUncheckedIndexedAccess` MUST be set to `true` in `tsconfig.json`.** This prevents the entire category of `array[i]` → `undefined` runtime errors that `strict: true` alone does not catch.
4. **`pnpm check` MUST pass before completion.** This is `tsc --noEmit` over the entire `src/` tree. Zero errors. New `// @ts-ignore` / `// @ts-expect-error` requires a paired comment justifying it AND an issue link. No new `// @ts-ignore` in CI — `--max-warnings=0` on the TSC diagnostics surface.
5. **`pnpm format -- --check` MUST pass before completion.** Engineer runs `pnpm format` to auto-fix, then `--check` to verify.
6. **`pnpm lint` MUST pass before completion.** See 8FA-FE-12 for the full rule set. `--max-warnings=0` in CI. New `eslint-disable` comments require a paired `// reason: …` comment AND an issue link.
7. **No inline imports.** Every `import` statement is at the top of the module. The single allowed exception is `React.lazy(() => import('...'))` at module-level scope for route-level code-splitting.
8. **Exhaustive switches over discriminated unions.** Switches over a discriminated union (or a string literal union) MUST end with an exhaustiveness check:
   ```ts
   switch (event.type) {
     case 'click': return handleClick(event);
     case 'submit': return handleSubmit(event);
     default: {
       const _exhaustive: never = event;
       throw new Error(`Unhandled event type: ${(event as { type: string }).type}`);
     }
   }
   ```
   This catches missed cases at compile time when a new variant is added.
9. **No `console.log` in committed code.** Use the project's logger (server) or `console.warn` / `console.error` only for genuinely warn-or-error situations. Debug `console.log` calls MUST be deleted before opening a PR.
10. **No unused exports / imports.** TypeScript's `noUnusedLocals` and `noUnusedParameters` SHOULD be on. Unused imports get removed before commit.
11. **Prefer `import type` for type-only imports.** Reduces bundle weight and clarifies intent.
12. **No inline TODO / FIXME without an issue link.** During AI-assisted refactors, model-generated TODOs accumulate silently. Required format: `// TODO(8fa-1234): description`. A bare `// TODO` or `// FIXME` fails CI once the lint rule lands.

## Design guardrails

1. **Compile-time over runtime.** Prefer Zod (`src/shared/`) parsing at the boundary + plain TypeScript types inside the slice over runtime type guards scattered through component code.
2. **No `as` casts at module boundaries.** If you find yourself reaching for `as Foo`, the upstream type is wrong — fix it there.

## Verification

- `pnpm check` exits 0.
- `pnpm format -- --check` exits 0.
- `pnpm lint` exits 0 (`--max-warnings=0`).
- `bash .cursor/standards-checks/run.sh --changed` exits 0.
- Search for forbidden patterns:
  - Inline imports: `rg "await import\\(" src/client src/shared` returns only React.lazy callsites.
  - `// @ts-ignore` without justification: `rg "@ts-ignore" src` lines are reviewed in PR.
  - Stray `console.log`: `rg "console\\.log" src/client src/shared` returns 0 hits.
  - Bare `as any`: `rg "\bas any\b" src/client src/shared` returns 0 hits.
  - Bare TODO/FIXME: `rg "//\s*(TODO|FIXME)[^(]" src/client` returns 0 hits.

## Owner persona

Senior Engineer (runs the gates) + Senior Standards Process Engineer (authors mechanical Semgrep / ESLint rules as new patterns emerge).
