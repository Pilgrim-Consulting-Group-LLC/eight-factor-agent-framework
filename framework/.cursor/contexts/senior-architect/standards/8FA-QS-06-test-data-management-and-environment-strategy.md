# 8FA-QS-06 — Test data management and environment strategy

**Applies to:** all stacks when tests, smoke checks, or integration verification depend on data setup, tenant context, or environment assumptions.

## Intent

Test data concerns are otherwise scattered across 8FA-QS-02 and ad hoc PR notes. This shard centralizes the expectations for how test data is created, maintained, isolated, and cleaned up — so that verification is repeatable and does not pollute shared environments.

## Principles

1. **State your data.** Every verification note must say what data was used: seed fixture, disposable record, mocked dependency (LLM provider, integration), or staging tenant.
2. **Isolate by default.** Tests should not depend on shared mutable state. When shared state is unavoidable, document reset/setup expectations.
3. **Clean up or prove safety.** If verification mutates data, say how it was reset or why the mutation is safe (idempotent write, rollback path, transaction-scoped, disposable record).
4. **Single store, by tenant.** Per **8FA-DATA-01**, MySQL is the system of record. State which tables and which `agencyId` / `clientId` the path exercised.

## Fixture conventions

### Server (Node.js + Vitest)

- Use factory functions that produce typed fixture objects matching the relevant Drizzle row shapes and Zod schemas (8FA-TRPC-01). Centralize them per module under `src/server/<module>/__fixtures__/` so neighboring tests can reuse them.
- For DB-backed Vitest tests, prefer one of:
  - per-test transaction that rolls back at teardown, or
  - per-suite ephemeral schema / database (Testcontainers, scripted migration on a disposable schema name).
- Mock external HTTP via the shared HTTP client's test transport (8FA-INTEGRATIONS-01) rather than calling third parties.
- Mock LLM providers via the `LLMProvider` port (8FA-LLM-01) — never call a real model from CI.

### Client (React + Vitest + Testing Library)

- Mock the tRPC client (`createCaller` for thin server-side cases, MSW or a typed `trpcMock` for client-side) — do not hit a live server from a unit test.
- Component test data lives next to the component (`__fixtures__/` or `*.fixtures.ts`).
- For end-to-end browser journeys (8FA-QS-03), use a dedicated test agency/client tenant with seeded data, never production accounts.

### Webhook / integration handlers

- Maintain JSON request fixtures (Stripe events, Meta/Google webhook payloads, OAuth callbacks) per handler, with at least: good signature, bad signature, replay, malformed payload.
- Fixtures live alongside the handler tests.
- Verify signature checks and idempotency keys per **8FA-INTEGRATIONS-01**.

### Drizzle migrations

- Migration verification must include a forward + rollback dry run on a disposable schema. Capture the diff and (where it matters) `EXPLAIN ANALYZE` against representative row counts per **8FA-DATA-04**.
- Do not write test data directly to production schemas.

## Tenant and permission context

- When testing tenant-scoped behavior, state the `agencyId` and `clientId` and the role used.
- For multi-tenant verification, test with at least two tenants to confirm isolation — one that should see the data and one that should not. This applies to tRPC procedures, Drizzle repos, LLM context (8FA-LLM-01), and integration sync (8FA-INTEGRATIONS-01).
- Do not use superadmin/root credentials for normal-path verification unless specifically testing admin flows.

## Environment expectations

| Environment | Purpose | Data expectations |
|-------------|---------|-------------------|
| Local (dev) | Unit tests, static analysis, small integration tests | Fixtures, mocks, local MySQL with seed data, mocked `LLMProvider` |
| Staging | Smoke, browser journeys, integration paths requiring real infra | Dedicated test agencies/clients; sandbox provider credentials (Stripe test mode, Meta/Google test ad accounts); no production PII |
| CI | Automated gates (lint, typecheck, Vitest) | Self-contained fixtures only; no external service calls; no real LLM calls |

When a test requires an environment that is not currently available, document the gap per **8FA-QS-01** rather than silently skipping verification.

## Anti-patterns

| Anti-pattern | Problem | Fix |
|-------------|---------|-----|
| "Works on my machine" data | Not reproducible | Use committed fixtures or documented seed scripts |
| Shared mutable staging row | Test pollution, false passes | Use disposable records or per-test isolation |
| Production data in test output | PII risk | Use anonymized fixtures; follow **8FA-SEC-04** |
| Hard-coded `agencyId` / `clientId` in tests | Breaks when tenant is removed | Use fixture constants or factory functions |
| Real LLM call in CI | Cost, flakiness, secrets in CI | Mock `LLMProvider`; replay recorded responses |
| Real outbound HTTP in CI | Flakiness, rate limits, secrets in CI | Use shared HTTP client's test transport with recorded fixtures |
| Skipping data cleanup | Accumulating garbage in staging | Document cleanup or use TTL-based test records |

## Companions

- **8FA-QS-01** — verification evidence and acceptance mapping.
- **8FA-QS-02** — integration testing and data isolation.
- **8FA-NODE-05** — Node.js / Vitest testing strategy.
- **8FA-TEST-01** — contract and integration testing.
- **8FA-DATA-01** — single data store ownership.
- **8FA-DATA-02** — MySQL schema and Drizzle migrations.
- **8FA-DATA-04** — query optimization and EXPLAIN review.
- **8FA-DRIZZLE-01** — Drizzle repo conventions and tenant predicates.
- **8FA-TRPC-01** — tRPC procedure / `createCaller`.
- **8FA-LLM-01** — LLM call sites and mocking via `LLMProvider`.
- **8FA-INTEGRATIONS-01** — outbound HTTP / webhook fixtures and idempotency.
- **8FA-SEC-02** — tenant isolation and trust boundaries.
- **8FA-SEC-04** — PII and logging hygiene.
