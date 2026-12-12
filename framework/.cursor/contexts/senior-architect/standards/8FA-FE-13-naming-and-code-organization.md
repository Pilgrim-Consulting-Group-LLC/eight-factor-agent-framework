# 8FA-FE-13 — Naming and code organization within a file

**Stack:** TypeScript 5.9 + React 19 (`src/client/`, `src/shared/`)
**Evidence:** `src/client/` — any component or hook file

## Intent

Predictable internal file structure is the most important AI-friendliness lever after file-size. LLMs (and humans) parse files top-to-bottom; when every file follows the same section order and naming conventions, a reader can locate, understand, and safely modify any unit without loading 2,000-line files into context. This shard encodes those conventions so Cursor can enforce them consistently.

## Rules

### Section order (mandatory for any file > 80 LOC)

1. Imports (grouped — see R8)
2. Type definitions (`type`, `interface`)
3. Module-level constants (`UPPER_SNAKE_CASE`)
4. Helper functions (pure, no React)
5. Sub-components (only when 8FA-FE-01 R10 allows them inline)
6. **The default export** — the main component or hook
7. *(Forbidden: any code below the default export other than `displayName` assignments)*

### Section markers

Files > 200 LOC use comment dividers between sections:
```ts
// ─── Types ─────────────────────────────────────────────────────────────────

// ─── Helpers ────────────────────────────────────────────────────────────────

// ─── Component ──────────────────────────────────────────────────────────────
```

### Naming conventions

2. **Components:** `PascalCase`. File name matches component name.
3. **Hooks:** `use{Verb}{Noun}` (`useFetchOrders`) or `use{Noun}` when the hook *is* the noun (`useClientHealth`). File name matches hook name.
4. **Helpers:** `camelCase`.
5. **Types/interfaces:** `PascalCase`. Discriminated-union types end with a role suffix: `State`, `Event`, `Props`, `Result`, `Action`.
6. **Constants:** `SCREAMING_SNAKE_CASE` only for true module-level immutable constants (`MAX_UPLOAD_BYTES`). `camelCase` `const` for everything else.
7. **Booleans:** prefixed `is`, `has`, `can`, `should` (`isLoading`, `hasUnsavedChanges`). Never bare `loading` or `error` as a prop name — they collide with TanStack Query's own field names.
8. **Event handlers:** prefixed `handle` (`handleSubmit`, `handleClientChange`). Props that receive them are prefixed `on` (`onSubmit`, `onClientChange`).
9. **Async functions:** when not obvious from context, use verb-object form (`fetchOrders`, `loadClient`).
10. **No abbreviations** in identifiers visible across module boundaries. `useUserPreferences`, not `useUserPrefs`. Allowed exceptions: `id`, `url`, `api`, `db`, `ui`, `err`, `ref`.

### Branded types for primitive IDs

11. Numeric and string IDs that flow across the app MUST be branded so `clientId` and `agencyId` are not structurally interchangeable:
    ```ts
    // src/shared/types/ids.ts
    export type ClientId = number & { readonly __brand: 'ClientId' };
    export type AgencyId = number & { readonly __brand: 'AgencyId' };
    export type UserId   = number & { readonly __brand: 'UserId' };

    export const toClientId = (n: number): ClientId => n as ClientId;
    export const toAgencyId = (n: number): AgencyId => n as AgencyId;
    export const toUserId   = (n: number): UserId   => n as UserId;
    ```
    The Zod schemas in `src/shared/schemas/` produce branded types via `.transform(toClientId)`. Refactor target: every `number` parameter named `*Id` becomes the corresponding branded type.

### Module and file discipline

12. **One concept per file.** `OrderRow.tsx` exports `OrderRow` and its props type. `OrderRow.skeleton.tsx` is separate. A file named `utils.ts` is a dumping ground — split it.
13. **No `lib/utils.ts` dumping grounds.** Cross-cutting helpers live in `lib/` with focused names (`lib/formatCurrency.ts`, `lib/parseSearchParams.ts`). The single `lib/utils.ts` is reserved for `cn` and similar one-liners that have no better home.

### Import ordering (enforced by Prettier + ESLint `import/order`)

14. ```ts
    // 1. React core (`react`, `react-dom`)
    // 2. Third-party packages (alphabetical)
    // 3. Absolute project imports (`@/lib/...`, `@/components/...`, `@/features/...`)
    // 4. Same-slice relative imports (`./Subcomponent`, `../types`)
    // 5. Type-only imports (with `import type`) — grouped at end of their section
    // 6. Side-effect imports last (CSS, polyfills) with a paired comment
    ```
    Blank line between groups. AI agents reason about a file's surface area faster when imports are grouped.

## Verification

- Reviewer-driven during refactor; partially automated via ESLint `import/order` once 8FA-FE-12 lands.
- `rg "type [A-Z][a-zA-Z]+ = " src/client | rg -v "State$\|Event$\|Props$\|Result$\|Action$\|Id$\|Context"` — hits are reviewed for missing role suffix.
- `rg "\bany\b" src/shared/types/ids.ts` returns 0 hits (branded types use no `any`).

## Companions

8FA-FE-01 (file layout), 8FA-FE-12 (ESLint import ordering), 8FA-FE-18 (AI-friendliness invariants), 8FA-FE-19 (custom hook naming).

## Owner persona

Senior Architect (conventions + branded types) + Senior Engineer (per-file compliance).
