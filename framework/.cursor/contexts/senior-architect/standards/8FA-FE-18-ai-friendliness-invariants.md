# 8FA-FE-18 — AI-friendliness invariants

**Stack:** TypeScript 5.9 + React 19 (`src/client/`, `src/shared/`)
**Evidence:** entire `src/client/` tree

## Intent

These are the meta-standards that make the codebase navigable by Cursor and Claude Code without loading the entire repo into context. Every other 8FA-FE-* shard serves some combination of correctness, performance, or maintainability. This shard serves navigability — the property that an AI agent (or a new engineer) can locate, understand, and safely modify any unit of code without loading 2,000 lines into context.

## Rules

1. **Every file answers "what" in its first 30 lines.** Imports + either a top-of-file 1–3 sentence comment describing the file's role, OR a JSDoc on the default export. AI context windows are expensive — front-loaded purpose statements pay back many-fold.

2. **No file > 500 LOC (inviolable).** This is the single most important AI-friendliness invariant. An LLM processing a 2,000-line file loses the beginning of the file before it reaches the end. Currently 25 files exceed 500 LOC, 10 exceed 1,000. Every file beyond 500 LOC is tracked in `REFACTOR_REGISTER.md` (8FA-FE-17) and targeted for decomposition. No new file may be merged that exceeds 500 LOC — this applies to tRPC routers, page components, Drizzle schemas, and everything else.

3. **Imports are sorted and grouped** (per 8FA-FE-13 R14, enforced by ESLint `import/order`). AI agents reason better about a file's dependencies when imports are in a predictable order.

4. **One concern per file.** A file that exports a component AND a Zod schema AND a helper is three files masquerading as one. Composition is cheap; understanding a mixed file is expensive.

5. **Predictable file naming.** Given a slice name, a reader (human or AI) should be able to predict the file paths without searching:
   ```
   features/orders/queries/useOrderList.ts
   features/orders/components/OrderRow.tsx
   features/orders/components/OrderRow.skeleton.tsx
   features/orders/types.ts
   features/orders/index.ts
   ```
   Deviations require a justification comment or an `index.ts` re-export that makes the path discoverable.

6. **`index.ts` files are < 30 LOC and contain only re-exports.** No logic, no transformations, no side effects. The `index.ts` is the slice's API contract.

7. **No "magic" side-effect imports without a comment.** A file that depends on a side-effect import (e.g. a CSS file, a module that sets globals) includes an explicit comment:
   ```ts
   // imports global Tailwind base styles — must run before any component renders
   import '@/styles/globals.css';
   ```

8. **Tests are co-located** (already required by 8FA-FE-07). `OrderRow.tsx` + `OrderRow.test.tsx` in the same folder. An AI agent fixing a bug sees the test alongside the code it describes.

9. **Every public export has a stable name.** Renaming a hook from `useOrderList` to `useOrders` is a breaking change to slice consumers; renames are tracked in the migration register (8FA-FE-17).

10. **`// 8fa-decision:` comments are stable.** Don't refactor away a decision comment unless the decision has actually changed (8FA-FE-14 R7). These are AI's training signal for *why* the code is the way it is.

## How to use this shard during code review

Ask for each changed file:
- [ ] Does the file answer "what" in its first 30 lines?
- [ ] Is the file ≤ 500 LOC after the change?
- [ ] Are imports sorted and grouped?
- [ ] Is there only one concern in the file?
- [ ] Does the naming match the predictable pattern for this slice?
- [ ] Does any new `index.ts` contain logic or side effects?
- [ ] Are all side-effect imports commented?
- [ ] Is there a co-located test?

## Verification

- `find src/client -name '*.tsx' -o -name '*.ts' | xargs wc -l | awk '$1 > 500' | grep -v total` returns 0 hits.
- `rg "^import" src/client --include="*.ts" --include="*.tsx" | rg -v "^import type"` — imports are at the top of each file (no inline imports outside `app/routes.tsx`).
- `wc -l src/client/features/*/index.ts` — all under 30 LOC.

## Companions

8FA-FE-01 (file layout + size ceiling), 8FA-FE-13 (naming conventions), 8FA-FE-14 (comments), 8FA-FE-17 (migration register).

## Owner persona

Senior Architect (invariant definitions) + all Engineers (compliance during PRs).
