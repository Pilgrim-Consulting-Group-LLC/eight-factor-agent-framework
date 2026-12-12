# 8FA-NODE-05 — Node.js testing strategy

**Stack:** Node.js 24 + TypeScript — Express + tRPC server, scripts, agent / cron runners, integration workers  
**Evidence:** Vitest configuration, co-located `*.test.ts` files under `src/server/`

## Intent

Define testing expectations for Node.js code: what to test, how to structure tests, and how to maintain a trustworthy test suite.

## Rules

1. **Test pyramid.** Prioritize: many unit tests (fast, isolated) > fewer integration tests (real I/O boundaries) > minimal E2E tests (full system). Do not invert this pyramid.
2. **Unit tests for business logic.** Every service module with conditional logic, data transformation, or calculation must have unit tests. Pure functions are the easiest to test — design for them.
3. **Integration tests for boundaries.** Drizzle queries, external API calls (via the shared HTTP client), webhook handlers, LLM provider port — test these with real (or containerized) dependencies, not just mocks. See 8FA-TEST-01 for the contract surface.
4. **Test file placement.** Tests are co-located with the code they exercise. `src/server/<module>/services/foo.service.ts` → `src/server/<module>/services/foo.service.test.ts`. This matches 8FA-ARCH-01.
5. **Arrange-Act-Assert.** Every test follows: set up state → perform action → assert result. Keep each section visually distinct.
6. **Descriptive test names.** `it('returns inactive status for expired subscription')` not `it('works')`.
7. **Mock at boundaries, not everywhere.** Mock external HTTP calls, database clients, and cloud SDKs. Do not mock internal modules — that couples tests to implementation.
8. **Deterministic tests.** No dependence on wall-clock time (`Date.now()`), random values, or network availability. Use dependency injection to provide controlled clocks and random seeds.
9. **Snapshot tests sparingly.** Snapshots are acceptable for serialized output (JSON API responses, rendered templates). Do not snapshot large objects — changes become hard to review.
10. **Coverage targets.** ≥ 70% line coverage on business logic modules. Coverage is a ratchet — do not decrease it on changed files.

## When to write tests

| Change type | Test expectation |
|------------|------------------|
| New service with logic | Unit tests required |
| Bug fix | Regression test that fails without fix |
| New tRPC procedure | Unit test for the service it delegates to + at least one Vitest case via `createCaller` covering input/output schema (8FA-TEST-01) |
| New Drizzle repo method | Integration test against real MySQL (8FA-DRIZZLE-01) covering tenant predicate behavior |
| New LLM call site | Unit test against the mocked `LLMProvider` covering Zod-parse and tool-call shape (8FA-LLM-01) |
| New webhook handler / outbound integration | Vitest with recorded fixtures covering good signature / bad signature / replay / 429 / timeout (8FA-INTEGRATIONS-01) |
| Refactor (no behavior change) | Existing tests pass; no new tests required |
| Script / one-off tooling | Tests encouraged but not mandatory for truly disposable scripts |

## Design guardrails

1. **Dependency Inversion (D):** If you cannot test a module without importing half the application, it has too many hidden dependencies. Accept dependencies as parameters.
2. **Single Responsibility (S):** Small modules with one purpose are easy to test. If test setup exceeds 30 lines, the module under test likely does too much.
3. **Liskov (L):** Test doubles must honor the same interface contracts as production implementations.

## Verification

- New business logic has corresponding test files.
- Test suite passes in CI without flakiness.
- No tests make real network calls to external services.
- Coverage does not decrease on changed modules.

## Companions

- **8FA-NODE-01** — project structure (where tests live).
- **8FA-NODE-02** — quality gates and test commands.
- **8FA-QS-01** — verification evidence and acceptance.
- **8FA-QS-04** — flake discipline.
- **8FA-TEST-01** — contract and integration testing.
- **8FA-DRIZZLE-01** — Drizzle repo testing conventions.
- **8FA-TRPC-01** — tRPC `createCaller` test pattern.
- **8FA-LLM-01** — LLM call-site test pattern.
- **8FA-INTEGRATIONS-01** — outbound integration / webhook test pattern.
