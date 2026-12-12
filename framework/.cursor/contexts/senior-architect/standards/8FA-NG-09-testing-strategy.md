# 8FA-NG-09 — Testing strategy (unit, component, integration, e2e)

**Stack:** Jest (preferred) or Karma + Jasmine, Angular Testing Library, Playwright (preferred) or Cypress for e2e
**Evidence:** `*.spec.ts` co-located with source, `e2e/` directory, `jest.config.ts` or `karma.conf.js`
**Enforcement:** CI gate (coverage thresholds) + `automated:eslint` (fdescribe/fit check)

## Intent

Tests are how the codebase stays AI-rewritable: every refactor either passes the same test suite or the diff to the test suite is small and reviewable. Define what tier of test each kind of code earns, and where the gates sit.

## Rules

1. **Test-pyramid tiers.**
   - **Unit tests** — pure functions, pipes, validators, utilities. Run in milliseconds. Required for every pure function.
   - **Component tests** — render the component with `TestBed` + Angular Testing Library, exercise inputs/outputs and user interactions. Use `provideHttpClientTesting`. Required for every standalone component with non-trivial logic (≥ 1 input/output OR ≥ 1 conditional render branch).
   - **Integration tests** — multi-component flows within a slice (page + child components, with mocked services). Required for every page component that orchestrates state.
   - **E2E tests** — full app, real HTTP to a test backend. Required for critical user journeys identified in the WU.
2. **Component tests use Angular Testing Library.** Prefer `render(ComponentUnderTest, { … })` with `screen.getByRole(...)` queries over `By.css('.foo')`.
3. **No `fixture.detectChanges()` in places where Angular's autoChangeDetection covers it.** ATL's `render()` enables auto-CD; explicit `detectChanges()` calls are flagged for removal.
4. **Test names follow Given-When-Then or "should X when Y".**
   ```ts
   it('should disable submit button when form is invalid', () => { … });
   it('should emit orderCreated when submit succeeds', () => { … });
   ```
5. **Mocks honor the production contract (LSP).** A mock service implementing `OrdersApiService` returns the same shape, throws the same `ApiError` types, and respects the same Observable completion semantics as the real service.
6. **`provideHttpClientTesting()` for HTTP-level integration tests.** Don't mock at the API service layer when the goal is testing the HTTP integration; mock at the HTTP layer with `HttpTestingController` so the API service is exercised end-to-end.
7. **Coverage targets.**
   - Pure functions / pipes / validators / store reducers: ≥ 90% line coverage.
   - Services with logic: ≥ 75% line coverage.
   - Components: ≥ 60% line coverage.
   - Coverage MUST NOT decrease on changed files in a PR.
8. **Critical-path E2E journeys are listed in the QS / QA plan** (mirrors 8FA-QS-03). Each journey has a Playwright spec and a manual fallback documented.
9. **Flake budget is zero.** A flaky test is a broken test. Quarantine + fix is acceptable for ≤ 24 h; longer than that and the test is removed and a ticket filed.
10. **No tests on private methods.** If a method is interesting enough to test, it's part of the public surface.
11. **Snapshot tests are bounded.** Inline snapshots up to ~30 lines are acceptable for stable outputs. Larger snapshots are forbidden.
12. **Tests avoid time and randomness.** Use `jest.useFakeTimers()` (or Jasmine clock) for time-based logic. Inject a `Clock` / `RandomService` into code that needs current time / random — never call `Date.now()` or `Math.random()` directly in production code under test.

## Design guardrails

1. **Testability is the cleanest mechanical signal of SOLID-DIP compliance.** A component or service that's hard to test is almost always tightly coupled to a singleton or to the runtime — fix the design, not the test.
2. **Single Responsibility (S):** Each test asserts one behavior.

## Verification

- `npm run test -- --coverage` exits 0 with thresholds met.
- `npm run e2e` exits 0 in CI.
- Every component file has a sibling `*.spec.ts` (or a documented exception).
- `rg "fdescribe|fit\\(" src/app` returns 0 hits (no focused tests committed).

## Companions

8FA-NG-02 (lint), 8FA-NG-03 (component design), 8FA-NG-12 (AI-friendliness), 8FA-FE-07 (parallel React testing), 8FA-NODE-05, 8FA-QS-01.

## Owner persona

Senior Engineer (writes the tests) + Senior QA (test plan, journey coverage, flake discipline).
