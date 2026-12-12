# Skill: Test data and environment review

Review whether test data, fixtures, and environment assumptions are sufficient, isolated, and safe. Operationalizes **8FA-QS-06**.

## When to use

- A unit of work or PR requires specific data setup for verification
- Verification evidence references staging data, tenant context, or seed fixtures
- A change involves migrations, data backfills, or schema changes
- You need to assess whether test data introduces PII risk or pollution

## Inputs

- Verification evidence (data context claims)
- Unit brief (data setup requirements)
- Diff (fixture files, migrations, test changes)
- 8FA-QS-06 expectations

## Review dimensions

### 1. Data provenance

For each piece of verification evidence, check:

| Evidence item | Data source stated? | Source type | Reproducible? |
|---------------|--------------------|-----------| --------------|
| {test or smoke step} | Y / N | Fixture / Seed / Staging tenant / Mock / Production read | Y / N |

Per 8FA-QS-06 principle 1: every verification note must state what data was used.

### 2. Isolation assessment

| Check | Pass? | Notes |
|-------|-------|-------|
| Tests do not depend on shared mutable state | Y / N | … |
| Fixtures are committed or documented (not "works on my machine") | Y / N | … |
| If shared state is used, reset/setup expectations are documented | Y / N | … |
| Multi-tenant tests use isolated tenants | Y / N / N/A | … |

### 3. Cleanup and safety

| Check | Pass? | Notes |
|-------|-------|-------|
| Mutable data is cleaned up or proven safe (idempotent, rollback path) | Y / N | … |
| No production PII in test output or fixtures | Y / N | {flag for 8FA-SEC-04} |
| TTL or expiry on disposable test records | Y / N / N/A | … |

### 4. Store alignment (per 8FA-DATA-01)

| Check | Pass? | Notes |
|-------|-------|-------|
| Evidence states which MySQL tables and which `agencyId` / `clientId` were exercised | Y / N | … |
| Drizzle integration tests run against real MySQL (Testcontainers, ephemeral schema, or dedicated CI database) | Y / N / N/A | … |
| MySQL tests use fixtures or migrations, not staging snapshots | Y / N / N/A | … |

### 5. Fixture conventions (per stack)

| Stack | Convention | Followed? |
|-------|-----------|-----------|
| Server (Vitest) | Factory functions, `__fixtures__/` co-located with the module, transaction rollback or per-suite ephemeral schema | Y / N / N/A |
| Client (Vitest + Testing Library) | Mocked tRPC client (`createCaller` or typed `trpcMock` / MSW), component fixtures co-located | Y / N / N/A |
| Webhook / integration handlers | JSON request fixtures with good signature / bad signature / replay / malformed cases (8FA-INTEGRATIONS-01) | Y / N / N/A |
| LLM call sites | Mocked `LLMProvider` per 8FA-LLM-01; recorded responses for deterministic Zod-parse cases | Y / N / N/A |
| Drizzle migrations | Forward + rollback dry run on disposable schema; EXPLAIN evidence captured for new query shapes | Y / N / N/A |

### 6. Tenant and permission context

| Check | Pass? | Notes |
|-------|-------|-------|
| `agencyId` and `clientId` stated | Y / N / N/A | … |
| Role / permission level documented | Y / N / N/A | … |
| Multi-tenant isolation tested with ≥ 2 tenants (one allowed, one denied) | Y / N / N/A | … |
| Superadmin credentials not used for normal-path verification | Y / N | … |

## Anti-patterns to flag

| Anti-pattern | Problem |
|-------------|---------|
| "Works on my machine" data | Not reproducible |
| Shared mutable staging row | Test pollution, false passes |
| Production PII in test output | Privacy risk (8FA-SEC-04) |
| Hard-coded `agencyId` / `clientId` in tests | Breaks when tenant removed |
| Real LLM call in CI | Cost, flakiness, secrets in CI (8FA-LLM-01) |
| Real outbound HTTP in CI | Flakiness, rate limits, secrets in CI (8FA-INTEGRATIONS-01) |
| Skipping data cleanup | Garbage accumulation in staging |

## Output

```markdown
## Test data review — {PR or unit title}

### Data provenance

| Evidence | Source | Reproducible | Issue |
|----------|--------|-------------|-------|
| … | … | … | … |

### Findings

- {isolation gaps, PII concerns, missing cleanup, store misalignment}

### Verdict

{Data strategy sufficient / Gaps to address / PII risk — escalate to Security}
```

## Escalation

- PII in test data: escalate to **Security** (8FA-SEC-04)
- Tenant isolation gaps: escalate to **Security** (8FA-SEC-02)

## Default companion shards

- **8FA-QS-06** — test data management and environment strategy
- **8FA-QS-02** — integration testing and data isolation
- **8FA-DATA-01** — single data store ownership
- **8FA-DRIZZLE-01** — Drizzle repo conventions and tenant predicates
- **8FA-TRPC-01** — tRPC `createCaller` test pattern
- **8FA-LLM-01** — LLM call-site test pattern
- **8FA-INTEGRATIONS-01** — outbound / webhook test pattern
- **8FA-SEC-02** — tenant isolation
- **8FA-SEC-04** — PII and logging hygiene
