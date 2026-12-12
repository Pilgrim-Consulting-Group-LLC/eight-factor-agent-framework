# QS-02 — Integration testing and data isolation

**Applies to:** changes that cross component / service boundaries, touch persistence, alter API contracts, or depend on external systems.
**Enforcement:** `peer-review` (QA) + `automated:integration-test` (project's integration-test command).
**Tier alignment:** all tiers when a WU touches more than one layer.

## When to load this shard

Load with [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) when a change:

- spans frontend ↔ backend
- changes controller / service / repository / query behavior
- adds migrations, backfills, or data-shaping logic
- depends on third-party APIs, webhooks, or side effects
- touches authorization or tenant scope (also see [`security-baseline-web/SEC-02`](../../security-baseline-web/standards/SEC-02-authorization-tenant-isolation-and-trust-boundaries.md))

## Expectations

1. Verify the **boundary where components meet**, not just the happy path inside one file.
2. Use data that reflects **tenant, permission, and state edge cases** when those concerns are in scope.
3. Prefer **isolated environments or reproducible fixtures** over production-like manual poking that cannot be repeated.
4. For integration behavior without automation, document the request / response path, environment assumptions, and data setup explicitly.

## Data isolation rules

- Do not rely on **shared mutable test data** without noting reset / setup expectations.
- Call out whether verification used **seed data**, a **staged tenant**, a **disposable record**, or a **mocked dependency**.
- For schema or hot-path query changes, pair verification with a rollback-assumption note.

## Evidence shape

Each integration-test row in the Completion Report should answer:

| Field | Example |
|-------|---------|
| Boundary tested | `POST /api/orders` → `OrderService.create()` → `orders` table |
| Data setup | Seeded tenant `tenant_123`, fixture user with `role:editor` |
| Expected outcome | 201 with envelope per project's response standard; row visible in `orders` |
| Negative case (if authz changed) | `tenant_456` user → 403 (per [SEC-02](../../security-baseline-web/standards/SEC-02-authorization-tenant-isolation-and-trust-boundaries.md)) |
| Cleanup | Transaction rolled back / disposable record / TTL fixture |

## Test pyramid discipline

Healthy distribution at the project level:

- **Unit tests** (~70%) — pure logic, no DB / no HTTP, mock collaborators only when needed
- **Integration tests** (~25%) — real DB / real HTTP boundary; slowest necessary fidelity
- **E2E / browser tests** (~5%) — critical user journeys only; per [QS-03](QS-03-smoke-and-manual-journey-verification.md)

A project layer that drifts to an inverted pyramid (lots of E2E, few unit tests) is a flake-and-cost smell — flag it in the Quality Plan.

## Anti-patterns

| Anti-pattern | Problem | Fix |
|--------------|---------|-----|
| Mocking the database in integration tests | Defeats the point | Use real DB with transactions or per-test schema |
| One huge "integration test" that exercises 12 features | Flaky, slow, hard to debug | Split per boundary |
| Tests that depend on order of execution | False passes / false failures | Each test sets up its own state |
| Tests that read production data | PII risk + flake | Use anonymized fixtures per [QS-06](QS-06-test-data-management-and-environment-strategy.md) |

## Companions

- [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) — evidence and acceptance mapping
- [QS-03](QS-03-smoke-and-manual-journey-verification.md) — smoke / manual coverage
- [QS-06](QS-06-test-data-management-and-environment-strategy.md) — fixtures & environments
- [QS-08](QS-08-contract-and-integration-testing.md) — contract testing across services
- **`security-baseline-web/SEC-02`** — tenant isolation negative cases
