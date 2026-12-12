# 8FA-DATA-01 — Data store overview, migration entry rules

**Stack:** MySQL 8 (mysql2) via Drizzle ORM 0.44 — `src/server/db/`, `drizzle/`
**Evidence:** `src/server/db/schema/*.ts`, `drizzle/migrations/`, repository files (`*.repo.ts`) under each module

## One store, one ORM

8figure runs a single relational store (**MySQL 8**) accessed exclusively through **Drizzle ORM**. There is no analytics warehouse, no NoSQL side store, and no parallel ORM. If a workload appears to demand a second store (timeseries warehouse, document store, search index), that is an Architect-level decision (8FA-ARCH-01 boundary discipline) and must follow the port + adapter pattern of 8FA-ARCH-02 — never an inline `if (storeKind === 'foo')` branch in the repo layer.

| Store | Use | Access pattern |
|-------|-----|---------------|
| **MySQL 8** | All persistent state — agencies, clients, users, integrations, watchdog signals, agents, reports, scheduled jobs, idempotency entries, webhook events, job failures | Drizzle repos (`*.repo.ts`) injected via `AppContext` (8FA-ARCH-04); SQL never appears outside repo files (8FA-DRIZZLE-01 rule 1) |

## Write ownership

Every table has a single owning module (8FA-ARCH-01). The owning module's `*.repo.ts` is the **only** code that writes to that table. Other modules read through the owning module's published service interface — never by importing another module's repo.

Cross-module writes (e.g. "the integrations module needs to update a watchdog row") go through the watchdog module's service contract or, for fan-out events, through the outbox + event-bus pattern described in 8FA-INTEGRATIONS-01 rule 3.

## Migrations (Drizzle generated)

- Schema lives under `src/server/db/schema/` (one file per module, owned by that module — 8FA-DRIZZLE-01).
- Migrations are **generated** by `pnpm drizzle:generate` against the schema diff and live under `drizzle/migrations/`. Hand-edited migrations are forbidden except to insert data backfills tied to the schema change.
- Commands: see [`../../8fa-delivery-workflows/REPO-COMMANDS.md`](../../8fa-delivery-workflows/REPO-COMMANDS.md) for the canonical generate / push / status / rollback recipes.
- **Backward compatibility:** the expand-then-contract migration pattern is the default for any non-trivial change on a large table — add the new column, deploy code that reads/writes both, backfill, then drop the old column in a follow-up migration. Never alter or drop a column in-place on a deployed table without a rollout plan (8FA-DEPLOY-01) and a tested rollback path.
- For non-trivial schema or data changes, capture release / rollback notes using [`../../../../../docs/framework/RELEASE-ROLLBACK.md`](../../../../../docs/framework/RELEASE-ROLLBACK.md).

## Review triggers

- Any change that **alters** production schema, **backfills** data, or **changes** query semantics on hot paths requires explicit review and 8FA-QS-01 verification evidence.
- Any change that affects **tenant scoping** (`agencyId`, `clientId`), exports, or PII columns must additionally cite 8FA-SEC-02 (tenant isolation) and 8FA-SEC-04 (logging / PII).
- Any change that introduces a new write path to an existing table from a non-owning module is an architectural smell — the work unit must explain why, and the reviewer should consider whether the table actually belongs to a different module.

## Companions

- [`../../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md`](../../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md) — canonical layer and store ownership summary.
- **8FA-DRIZZLE-01** — Drizzle ORM schema, repos, and migration discipline.
- **8FA-DATA-02** — MySQL schema design, indexing, and migration best practices.
- **8FA-DATA-04** — query optimization, EXPLAIN discipline, hot-path patterns.
- **8FA-DATA-05** — retention, archival, PII deletion pipeline.
- **8FA-DATA-07** — connection management, pooling, timeouts.
- **8FA-DATA-08** — backup, restore, disaster recovery.
- **8FA-ARCH-01** — table ownership inside the modular monolith.
- **8FA-ARCH-04** — DB handle injected via `AppContext`, never read at module scope.
- **8FA-NODE-01** — where repo / schema files live in the project tree.
- **8FA-NODE-02** — quality gates including migration verification.
- **8FA-SEC-02** — tenant isolation and trust boundaries on every query.
- **8FA-SEC-04** — logging, PII, secrets, and config hygiene.
- **8FA-SEC-09** — OWASP API mapping when public surfaces change.
