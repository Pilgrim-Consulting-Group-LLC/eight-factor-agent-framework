# QS-06 — Test data management and environment strategy

**Applies to:** all stacks when tests, smoke checks, or integration verification depend on data setup, tenant context, or environment assumptions.
**Enforcement:** `peer-review` (QA) + `manual-audit:quarterly` (audit of fixture cruft, stale data in non-prod environments).
**Tier alignment:** required across all tiers; environment matrix and rotation policy are `tier: standard` and above.

## Principles

1. **State your data.** Every verification note must say what data was used: seed fixture, disposable record, mocked dependency, or staging tenant.
2. **Isolate by default.** Tests should not depend on shared mutable state. When shared state is unavoidable, document reset / setup expectations.
3. **Clean up or prove safety.** If verification mutates data, say how it was reset OR why the mutation is safe (idempotent, rollback path, disposable record).
4. **Match the store.** If the project has multiple data stores (operational + analytics + cache + search), say which the verification path exercised.

## Fixture conventions (stack-family hints)

| Stack family | Recommended fixture pattern |
|--------------|------------------------------|
| **OO backends with DB** (PHP / Java / .NET / Ruby) | Framework's test-DB transaction trait; per-test rollback; seed via factory or fixture file under the project's test directory |
| **Module-style backends** (Node / Python / Go) | Factory functions that produce typed fixture objects; per-test transactions or per-test schema |
| **Async / event handlers** (Lambda / Cloud Functions / message queues) | JSON event fixtures alongside handler tests; one fixture per event source type |
| **Component-based frontends** | Mock service worker (MSW) or fetch-mock for HTTP; component fixtures via Storybook or testing-library factories |
| **Batch / ETL** | Synthetic small datasets that exercise edge partitions; never write test data to production tables |
| **Analytics / OLAP** | Use existing high-volume production data on read paths; do not fabricate synthetic volumes for stress tests; document `tenant_id` and date range used |

## Tenant and permission context

- When testing tenant-scoped behavior, **state the tenant identifier and permission level** used.
- For multi-tenant verification, test with **at least two tenants** to confirm isolation — one that should see the data and one that should not.
- Do not use **superadmin / root credentials** for normal-path verification unless specifically testing admin flows.

## Environment matrix

| Environment | Purpose | Data expectations |
|-------------|---------|-------------------|
| **Local (dev)** | Unit tests, static analysis, small integration tests | Fixtures, mocks, local DB with seed data |
| **CI** | Automated gates (lint, type check, unit tests, contract tests) | **Self-contained fixtures only**; no external service calls |
| **Staging / pre-prod** | Smoke, browser journeys, integration paths requiring real infra | Dedicated test tenants; **no production PII**; per-PR or per-feature isolation if possible |
| **Production** | Real users only | **Never** run destructive tests; observability (per [`security-baseline-web/SEC-04`](../../security-baseline-web/standards/SEC-04-logging-pii-secrets-and-config-hygiene.md)) is the validation surface |

When a test requires an environment that is not currently available, **document the gap** per [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) rather than silently skipping verification.

## Anti-patterns

| Anti-pattern | Problem | Fix |
|--------------|---------|-----|
| "Works on my machine" data | Not reproducible | Use committed fixtures or documented seed scripts |
| Shared mutable staging row | Test pollution; false passes | Use disposable records or per-test isolation |
| Production data in test output | PII risk | Use anonymized fixtures; follow [SEC-04](../../security-baseline-web/standards/SEC-04-logging-pii-secrets-and-config-hygiene.md) |
| Hard-coded tenant ID in tests | Breaks when tenant is removed | Use fixture constants or factory functions |
| Skipping data cleanup | Accumulates garbage in staging | Document cleanup or use TTL-based test records |
| Tests depend on existing staging "test_user" account | Breaks when account changes | Each test creates its own account (or transactionally rolls back) |

## Companions

- [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) — verification evidence and acceptance mapping
- [QS-02](QS-02-integration-testing-and-data-isolation.md) — integration testing and data isolation
- **`security-baseline-web/SEC-02`** — tenant isolation
- **`security-baseline-web/SEC-04`** — PII and logging hygiene
