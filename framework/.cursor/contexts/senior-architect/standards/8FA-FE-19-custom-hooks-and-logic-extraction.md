# 8FA-FE-19 — Custom hooks and logic extraction (Single Responsibility)

**Stack:** React 19 + TypeScript 5.9 (`src/client/`)
**Evidence:** `src/client/src/pages/Cro.tsx`, `src/client/src/pages/SeoGeo.tsx`, `src/client/src/contexts/AdminClientContext.tsx`

## Intent

The flip side of the co-located components rule (8FA-FE-01 R10). Component extraction handles UI; hook extraction handles *logic*. The current megaliths (Cro.tsx, SeoGeo.tsx, Email.tsx) bleed business logic — date formatting, derived state, mutation orchestration, multi-source state sync — directly into render functions. This is the second structural reason those files are huge, and it's invisible to a "just split into more components" rule. This shard makes logic extraction a first-class engineering discipline with concrete triggers and patterns.

## Rules

### Extraction triggers

1. Extract a custom hook when ANY of these apply:
   - A block of logic exceeds ~30 LOC inside a component body
   - Two or more components reference the same logic
   - Logic combines ≥ 2 of: `useState`, `useEffect`, `useQuery`/`useMutation`, `useContext`, derived calculations
   - The component's render function exceeds ~80 LOC of JSX after logic is removed (sign that state/effect logic still lives there)

### Hook design rules

2. **Single Responsibility per hook.** A custom hook owns one concern. Hooks named `useFooBar` that orchestrate three unrelated things get split.

3. **Pure or marked impure.** A hook is either:
   - **Pure-derived** — computes from props/context/query data, no `useEffect` writes, no `localStorage`, no navigation. This is the default mode.
   - **Effectful** — performs writes (URL, storage, network, DOM). MUST have a JSDoc `@sideEffects` line listing all side effects. Effectful hooks are kept as small as possible.

4. **Return shape is an object, not a tuple** — except for two-element `[value, setValue]` tuples (canonical React pattern). Objects let callers destructure with named keys, survive refactors when fields are added, and are self-documenting:
   ```ts
   // GOOD
   const { isLoading, healthScore, riskFactors, refresh } = useClientHealth(clientId);

   // BAD (positional — breaks on field add, not self-documenting)
   const [isLoading, healthScore, riskFactors, refresh] = useClientHealth(clientId);
   ```

5. **Async state uses `AsyncState<T>` discriminated union** (per 8FA-FE-11 R9). A hook wrapping a long-running operation returns `AsyncState<T>` — never four parallel booleans (`isLoading`, `isSuccess`, `isError`, `isIdle`).

6. **Dependency injection over context-coupling.** A hook that needs a context value SHOULD accept it as a parameter rather than calling `useContext` internally — this makes the hook testable without a provider:
   ```ts
   // BAD — coupled to <AdminClientProvider>
   function useClientStats() {
     const { selectedClientId } = useAdminClient();
     return trpc.stats.byClient.useQuery({ clientId: selectedClientId });
   }

   // GOOD — caller wires the context value; hook is standalone
   function useClientStats(clientId: ClientId | null) {
     return trpc.stats.byClient.useQuery({ clientId }, { enabled: !!clientId });
   }
   ```
   Exception: cross-cutting concerns (auth, theme) where context-coupling IS the point.

7. **Co-location.** Custom hooks are co-located with their primary consumer OR in `features/{slice}/hooks/`. Cross-slice hooks (used by ≥ 2 slices) live in `src/client/hooks/`.

8. **Every custom hook ships with a test** (per 8FA-FE-07 R3 logic-unit tier). Hooks combining queries are tested with RTL's `renderHook` + a TanStack Query test wrapper.

## Refactor targets in current code

| File | Logic to extract | Target hook | Type |
|------|-----------------|-------------|------|
| `Cro.tsx` inline `TestForm` (~200 LOC) | Mutation orchestration + date serialization | `useTestMutations` | Effectful |
| `Cro.tsx` inline `TestForm` | Form state management | `useTestForm` | Pure-derived |
| `AdminClientContext.tsx` `useEffect` chains | URL ↔ storage ↔ server sync | `useSelectedClientIdSync` | Effectful |
| `SeoGeo.tsx` date-range calculation | Repeated date derivation | `useDateRange` | Pure-derived |
| `Email.tsx` `KpiCard` formatter `useMemo` switch | Formatting logic | `formatKpiValue` (helper, not hook) | N/A |

## Verification

- Reviewer-driven; partially mechanical via "no `useEffect` in a component body whose total `useState` calls exceed 4" — a heuristic that flags extraction candidates.
- `rg "useState" src/client/features | awk -F: '{file[$1]++} END {for(f in file) if(file[f]>4) print file[f], f}'` — files with > 4 `useState` calls are extraction candidates.
- Every new effectful hook has a JSDoc `@sideEffects` line.
- Every custom hook in `features/*/hooks/` has a paired `.test.ts`.

## Companions

8FA-FE-01 (co-located components — the UI counterpart), 8FA-FE-04 (query hook wrappers), 8FA-FE-07 (hook tests), 8FA-FE-09 (state layer model), 8FA-FE-14 (JSDoc for hooks).

## Owner persona

Senior Architect (extraction decision + single-responsibility enforcement) + Senior Engineer (hook implementation).
