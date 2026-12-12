# 8FA-FE-01 — React 19 + Vite 7 project structure

**Stack:** React 19 + Vite 7 SPA (`src/client/`)
**Evidence:** `src/client/`, `src/vite.config.ts`, `src/tsconfig.json`

## Intent

Standardize how React + Vite code is organized so navigation, build, lazy loading, and testing stay predictable as the SPA grows. The frontend mirrors the modular-monolith vertical-slice approach the server uses (see 8FA-ARCH-*): each user-facing slice is self-contained, with cross-slice access going through tRPC procedures or shared primitives — never deep relative imports into another slice.

## Rules

1. **Single SPA root.** All client code lives under `src/client/`. The Vite root is `src/` and the production build emits to `src/dist/` (server bundle) and `src/dist/public/` (static SPA assets).
2. **Vertical-slice layout.** Within `src/client/`, each user-facing slice owns its own folder:
   ```
   src/client/
     app/                — root provider tree (QueryClient, tRPC, ThemeProvider, Toaster, Router)
       App.tsx
       providers.tsx
       routes.tsx        — Wouter route table
     components/         — shared, domain-agnostic primitives (shadcn-style + project-wide widgets)
       ui/               — Radix-based primitives (button, dialog, dropdown, etc.)
     features/{slice}/   — vertical slice owning its routes, components, hooks, queries, types
       routes/
       components/
       hooks/
       queries/          — tRPC hook wrappers, TanStack Query keys
       types.ts
       index.ts          — slice public surface (what other slices may import)
     hooks/              — cross-slice hooks (only when used by ≥ 2 slices)
     lib/                — cross-slice utilities (`cn`, formatters, date helpers)
     styles/             — Tailwind entry, CSS variables
   ```
3. **Slice imports go through `features/{slice}/index.ts`.** Importing `features/orders/components/OrderRow` from `features/customers/` is forbidden; if you need it, promote it to `components/` or expose it via the slice's `index.ts`.
4. **Path aliases.** Use the `@/` alias (configured in `tsconfig.json` + `vite.config.ts`) for imports rooted at `src/client/`. Never use `../../../` chains beyond two levels.
5. **One default export per file** for React components; everything else uses named exports. File name matches the component name (PascalCase): `OrderRow.tsx`, not `order-row.tsx`. **Barrel / aggregator files** (`index.ts`, slice public-surface files) use **only named re-exports** and contain no logic.
6. **Suffix-driven naming.** `*.queries.ts` (TanStack Query hooks), `*.hooks.ts` (state hooks), `*.types.ts` (Zod-derived types and discriminated unions), `*.test.tsx` / `*.test.ts` (Vitest), `*.stories.tsx` (if Storybook is added), `*.constants.ts` (module-level constants), `*.utils.ts` (pure helpers without React), `*.schemas.ts` (Zod schemas — live in `src/shared/schemas/` when shared with the server, not inside a slice).
7. **Routes live in the slice that owns the URL.** `features/orders/routes/OrdersPage.tsx`. The top-level `app/routes.tsx` only imports the page component and binds it to a Wouter `<Route>`.
8. **No inline imports.** All `import` statements at the top of the file. `await import('...')` inside a function body is forbidden except for explicit route-level code-splitting via `React.lazy` (8FA-FE-05).
9. **Hard file-size ceiling: 300 LOC soft / 500 LOC hard.** Files over 500 LOC MUST be decomposed before merge — no exceptions for tRPC routers, page components, or Radix primitives. Files approaching 300 LOC trigger a refactor notice in the PR. This is the single most important AI-friendliness lever in the codebase (see 8FA-FE-18).
10. **Co-located internal components.** If a sub-component is used by exactly one parent and exceeds ~40 LOC, extract it to a sibling file in the same slice folder — do NOT keep it as an inline `function Foo()` inside the parent file. This rule is the prerequisite for the file-size ceiling being enforceable.

## Migration rule

All **new code** MUST land under `features/{slice}/`. Existing code in `pages/` and `modules/` is migrated slice-by-slice during the refactor; until migrated, treat each top-level page file as its own implicit slice and import only via `@/pages/...` aliases — never via deep relative paths. Each migrated slice is tracked in `REFACTOR_REGISTER.md` (see 8FA-FE-17).

## Design guardrails

1. **Single Responsibility:** A slice owns its UI, queries, hooks, and types. If a file mixes UI, data fetching, and business rules, split.
2. **Dependency Inversion:** Components receive data via props or via TanStack Query hooks; they don't read global module-level state directly.
3. **Open/Closed:** Reusable primitives in `components/ui/` accept variants via `class-variance-authority`, never via deep prop branches.

## Verification

- `tsc --noEmit` passes with `strict: true`.
- Cross-slice deep imports return zero hits via grep: `rg "from ['\"]@/features/[^/]+/[^/]+/" src/client/features` (matches forbidden pattern; should match nothing other than `index` exports).
- Every page component is mounted from `app/routes.tsx`.
- File-size ceiling: `find src/client -name '*.tsx' -o -name '*.ts' | xargs wc -l | awk '$1 > 500' | grep -v total` returns 0 hits.
- No inline component function definitions inside another component body: reviewer scans changed files for `const [A-Z][a-zA-Z]+ = (` patterns inside component bodies.

## Companions

8FA-FE-17 (refactor migration register), 8FA-FE-18 (AI-friendliness invariants), 8FA-FE-13 (naming and file organization), 8FA-ARCH-03 (file-size ceilings).

## Owner persona

Senior Architect (cross-slice boundaries) + Senior Engineer (within-slice layout).
