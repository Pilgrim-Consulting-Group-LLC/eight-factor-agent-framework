# 8FA-QS-02 — Integration testing and data isolation

**Applies to:** changes that cross component/service boundaries, touch persistence, alter API contracts, or depend on external systems (LLM providers, ad platforms, payment, webhooks).

## When to load this shard

Load with **8FA-QS-01** when a change:

- spans `src/client/` and `src/server/`
- changes a tRPC procedure shape (input/output Zod), a service, or a Drizzle repo
- adds Drizzle migrations, backfills, or data-shaping logic
- depends on third-party APIs, OAuth, webhooks, or LLM calls
- touches inbound webhook handlers or background agents/cron

## Expectations

1. Verify the boundary where components meet, not just the happy path inside one file.
2. Use data that reflects tenant (`agencyId` / `clientId`), permission, and state edge cases when those concerns are in scope.
3. Prefer isolated environments or reproducible fixtures over production-like manual poking that cannot be repeated.
4. For integration behavior without automation, document the request/response path, environment assumptions, and data setup explicitly.

## Data isolation rules

- Do not rely on shared mutable test data without noting reset/setup expectations.
- Call out whether verification used seed data, a staged tenant, a disposable record, or a mocked dependency.
- For schema or hot-path query changes, pair verification with **8FA-DATA-02** / **8FA-DATA-04** and note rollback assumptions.
- Tenant scoping (`agencyId` / `clientId`) must be exercised; cross-tenant leakage tests belong here, not as an afterthought (see **8FA-SEC-02**).

## Evidence examples

- tRPC `createCaller` request + response summary for changed procedure behavior (input/output Zod schemas verified).
- Drizzle migration status plus tRPC / UI verification of the new shape.
- Multi-step browser flow that exercises both React client and server state change.
- Webhook fixture replayed against the handler with signature-good / signature-bad / replay-detected cases (see **8FA-INTEGRATIONS-01**).
- LLM call site exercised with mocked `LLMProvider` covering Zod-parse success and tool-call failure (see **8FA-LLM-01**).

## Repo layout (Vitest)

Follow **8FA-NODE-05** and **8FA-TEST-01**. Tests are co-located with the code they exercise:

- Server unit tests: `src/server/<module>/services/foo.service.test.ts`
- Server integration tests (real MySQL / shared HTTP client / mocked external): `src/server/<module>/**/*.integration.test.ts` (or whatever convention the module already uses — be consistent with neighbors).
- tRPC procedure tests via `createCaller(...)` against a per-test `AppContext`.
- Client tests: `src/client/<feature>/**/*.test.tsx` (Vitest + React Testing Library).

If automated coverage is impractical for a change, document **why** and substitute explicit manual/API evidence in the verification template (still per **8FA-QS-01**).

## Fixtures and reset expectations

- State **what data** was used: seeded agency/client, disposable row, mocked HTTP, mocked `LLMProvider`, or staged tenant (`agencyId`, `clientId`, role).
- If verification mutates data, say how it was **reset** (transaction rollback, schema reset, fixture cleanup) or why the change is safe (idempotent, rollback path).
- Drizzle integration tests must run against a real MySQL (Testcontainers, ephemeral schema, or a dedicated CI database) — not a mocked driver — when verifying query semantics or migration shape.
- Outbound-integration tests must use the shared HTTP client with a recorded fixture or test transport (per **8FA-INTEGRATIONS-01**); they MUST NOT hit a real third party.

## Example: good evidence (tRPC + persistence)

```text
Change: reports.updateClientFlags tRPC procedure updates client_flags row (MySQL).

Evidence:
- vitest: src/server/reports/services/reports.service.test.ts (pass)
- vitest: src/server/reports/router.test.ts via createCaller — input/output Zod
  enforced; 403 returned when caller's agencyId does not match clientId.
- Manual: logged in as test user (agencyId=42, clientId=7); invoked procedure
  via UI; confirmed row in client_flags scoped to clientId=7 (SQL snippet in PR).
- Not covered: cross-agency cascade (out of scope for this PR; existing
  scoping test in tenancy/ remains green).
```

## Companions

- **8FA-QS-01** — verification evidence and acceptance mapping.
- **8FA-QS-03** — smoke/browser/manual coverage.
- **8FA-NODE-05** — testing strategy.
- **8FA-TEST-01** — contract and integration testing.
- **8FA-DATA-02** — MySQL schema, indexing, and Drizzle migrations.
- **8FA-DATA-04** — query optimization and EXPLAIN review.
- **8FA-DRIZZLE-01** — Drizzle repo conventions and tenant predicates.
- **8FA-TRPC-01** — tRPC procedure shape and `createCaller`.
- **8FA-SEC-02** — tenant isolation and trust boundaries.
- **8FA-INTEGRATIONS-01** — outbound HTTP, webhooks, idempotency, retries.
- **8FA-LLM-01** — LLM call sites and prompt safety.
