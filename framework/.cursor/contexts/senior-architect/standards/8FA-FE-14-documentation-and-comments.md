# 8FA-FE-14 — Documentation and code comments

**Stack:** TypeScript 5.9 + React 19 (`src/client/`, `src/shared/`)
**Evidence:** any hook or component file in `src/client/`

## Intent

AI-friendliness requires that intent be legible without reading the implementation. JSDoc is how an LLM understands a function's contract from hover help; "why" comments are how it understands non-obvious decisions. This shard defines the comment discipline that makes the post-refactor codebase navigable by both engineers and AI agents.

## Rules

1. **Public exports of every slice's `index.ts` get JSDoc.** At minimum: a one-sentence description, `@param` for non-obvious parameters, `@returns`, and a `@example` where the usage pattern is not obvious. Cursor surfaces JSDoc as hover help — this is high leverage.

2. **Custom hooks get JSDoc covering:**
   - What the hook returns and its type
   - What triggers re-fetches or re-renders
   - Whether the hook has side effects (URL changes, `localStorage` writes, navigation) — list them in a `@sideEffects` tag if present
   - The `staleTime` choice for query hooks, documented with a rationale

3. **Forbid "what" comments; require "why" comments.**
   ```ts
   // BAD — narrates the code
   // increment counter
   counter++;

   // GOOD — explains a non-obvious constraint
   // debounce by 300ms because the search procedure rate-limits at 5 req/sec
   const debouncedSearch = useDebounce(search, 300);
   ```

4. **Decision records for non-obvious architectural choices.** When a choice inside a file diverges from what an engineer would naively expect, leave a `// 8fa-decision:` comment with a one-line rationale:
   ```ts
   // 8fa-decision: useState here, not URL — this filter is ephemeral and used only inside the modal
   const [localFilter, setLocalFilter] = useState('');
   ```

5. **`staleTime` choices are commented.** Every custom query hook documents its `staleTime`:
   ```ts
   return trpc.clients.list.useQuery(params, {
     staleTime: 5 * 60 * 1000, // 5 min — client list changes infrequently; revalidates on window focus
   });
   ```

6. **No misleading comments.** A comment that contradicts or no longer matches the code is worse than no comment. When changing logic, update the comment in the same commit.

7. **Don't refactor away `// 8fa-decision:` comments** unless the decision has actually changed — these are the AI's training signal for *why* the code is the way it is. Removing one requires a replacement explaining the new decision.

8. **README per slice (target state).** Each `features/{slice}/` eventually has a `README.md` with: purpose (one paragraph), owner, public surface (`index.ts` exports), data dependencies (which tRPC procedures), and known gotchas. Written when the slice is first migrated; updated when it materially changes.

## Verification

- Reviewer-driven; minimal automated checks.
- `rg "// TODO\b\|// FIXME\b" src/client | grep -v "(8fa-"` returns 0 hits (all TODOs are linked).
- Every exported function in `features/*/queries/*.ts` has a JSDoc block (reviewer checks new files).
- Every custom hook with side effects has a `@sideEffects` JSDoc tag.

## Companions

8FA-FE-13 (naming conventions), 8FA-FE-18 (AI-friendliness), 8FA-FE-02 (no bare TODO/FIXME).

## Owner persona

Senior Architect (comment standards) + Senior Engineer (per-file compliance during refactor).
