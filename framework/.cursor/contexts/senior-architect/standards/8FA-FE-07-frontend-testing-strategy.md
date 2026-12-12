# 8FA-FE-07 — Frontend testing strategy (Vitest + React Testing Library)

**Stack:** Vitest 2 + React Testing Library (add `@testing-library/react` + `jsdom` env when first React component test is written)
**Evidence:** `src/vitest.config.ts`, `src/**/*.test.ts`, `src/**/*.test.tsx`

## Intent

Define the layered test strategy for the React client: what to test, how, with what runner, and what counts as evidence. Vitest is the single test runner across server + client + shared. Tests are co-located with source — no separate `tests/` mirror tree.

## Vitest canonical config

`src/vitest.config.ts` MUST set:
```ts
export default defineConfig({
  test: {
    globals: true,           // makes expect, describe, it, vi global — no per-file import
    environment: 'jsdom',    // for *.test.tsx React component tests
    setupFiles: ['./test/setup.ts'],
    include: ['src/**/*.test.{ts,tsx}'],
  },
});
```
`src/test/setup.ts` imports `@testing-library/jest-dom` for the extended matchers.

## Rules

1. **One runner: Vitest 2.** Configured per the canonical config above. Use the `jsdom` environment for `*.test.tsx` files and the default `node` environment for `*.test.ts` files where possible.
2. **Co-located tests.** A component at `features/orders/components/OrderRow.tsx` has its test at `features/orders/components/OrderRow.test.tsx`. The slice's `index.ts` does NOT export tests.
3. **Test pyramid (bottom-heavy):**
   - **Logic units** — pure functions, formatters, Zod schemas, query-key derivation: 70% of tests. Fast, deterministic, no DOM.
   - **Component tests** — render with RTL, assert on accessible queries (`getByRole`, `getByLabelText`), simulate input via `@testing-library/user-event`. Mock the slice's TanStack Query hooks. 25% of tests.
   - **Slice integration tests** — render a route's worth of components against an in-memory tRPC mock. Validate one user journey within the slice. 5% of tests.
   - **Browser smoke / E2E** — out of scope for this standard; tracked under 8FA-QS-03.
4. **Query by accessibility, not by test ID.** `getByRole('button', { name: /save/i })` over `getByTestId('save-btn')`. Test IDs are a last-resort tool — justify in a comment when used. `data-testid` attributes are stripped from production builds (via a Vite plugin or Babel transform) so they cannot be relied upon by analytics or third-party scripts.
5. **No snapshot tests of full component trees.** Snapshots are allowed for small, deliberate output (e.g. a formatter that returns a string). DOM snapshots create false-positive failures and noisy diffs.
6. **Mock at the slice's hook boundary, not at `fetch`.** A component test for `<OrderRow>` mocks `useOrderList`:
   ```ts
   vi.mock('@/features/orders/queries/useOrderList', () => ({
     useOrderList: () => ({ data: fakeOrders, isLoading: false, isError: false }),
   }));
   ```
   Do NOT mock `trpc.orders.list.useQuery` directly or mock `fetch`. This insulates tests from tRPC plumbing changes.
7. **Test the user-visible contract, not implementation details.** Asserting "after clicking Save, the row shows ✓" is fine. Asserting "the component called `setState` with `{ saving: true }`" is brittle.
8. **Forms.** Assert on the rendered error message (`getByText(/required/i)`), not Zod's internal state. The Zod schema itself is unit-tested separately in `src/shared/schemas/`. Also assert that server-side errors returned by a mutation are mapped back to the form fields (integration test).
9. **Route guards need a test.** Every guard MUST have at least one test asserting the redirect occurs for unauthenticated / unauthorized users.
10. **Discriminated async state coverage.** A component using `AsyncState<T>` (per 8FA-FE-11 R7) MUST have one test per state: `idle`, `loading`, `success`, `error`. Reviewers reject coverage that only tests the happy path.
11. **No timers without explicit control.** Tests involving `setTimeout` / debounce / `staleTime` use `vi.useFakeTimers()` and advance them deterministically.
12. **Verifier command for FE WUs.** Default `verifier_command` is `cd src && pnpm test -- --run --changed`.

## Baseline coverage target (refactor)

By the end of the refactor:
- Every component in `components/ui/` has at least one render + a11y test.
- Every `*.queries.ts` hook has a test asserting input shape and `enabled` gating.
- Every route guard has a test asserting redirect for unauthorized users.
- Page components are exempt during active refactor migration; coverage grows slice-by-slice as pages land in `features/`.

## Design guardrails

1. **A test that's hard to write is a design smell.** If you can't easily mock the slice hook, the hook may be doing too much.
2. **Test the seam, not both sides.** A tRPC procedure's logic is unit-tested on the server (8FA-NODE-05). A React component's interaction with it is tested with the procedure mocked.

## Verification

- `pnpm test` exits 0.
- A new component / hook ships with at least one test.
- New `*.test.tsx` files do not contain `getByTestId` without a paired justification comment.
- New tests do not contain raw `setTimeout` waits: `rg "setTimeout\\(" src/**/*.test.*` returns 0 hits outside `vi.useFakeTimers` callsites.
- Every guard file has a paired `.test.tsx`.

## Owner persona

Senior QA (strategy + coverage thresholds) + Senior Engineer (writing the tests).
