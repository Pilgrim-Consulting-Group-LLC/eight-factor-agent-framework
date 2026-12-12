# 8FA-DRIZZLE-01 — Drizzle ORM schema and queries

**Stack:** Drizzle ORM 0.44 + MySQL 8 (mysql2) — `src/server/db/`, `drizzle/`
**Source of truth:** `docs/plans/refactor/code-review.md` Part 3 (repository pattern) + Part 6.1 (schema discipline)

## Intent

Standardize how Drizzle is used across 8figure so that schema, queries, migrations, and tests follow one shape. Every table is owned by exactly one module's repository, every query is type-safe at compile time, and migrations are reproducible from `drizzle/migrations/`. The legacy `db.ts` (95+ exported functions) is the explicit anti-pattern we're refactoring out.

## Rules

1. **Schema lives in `src/server/db/schema/`**, one file per bounded context (e.g. `client.schema.ts`, `metric.schema.ts`, `watchdog.schema.ts`). The umbrella `src/server/db/schema/index.ts` re-exports every table for Drizzle's `drizzle({ schema })` initializer and for `drizzle-kit` migration generation.
2. **One module owns its tables.** A table appears in **one** module's repository. Cross-module reads go through the owning module's `index.ts` (e.g. `clients.repo.findById(id)` is called from `metrics.service.ts` via the `clients` module's public API), not by re-querying the table from another module's repo. This is the boundary 8FA-ARCH-01 enforces.
3. **All SQL is in `*.repo.ts` files.** Services, routers, agents, and signals MUST NOT import `db` and MUST NOT call `db.select()` / `db.insert()` / `db.update()` / `db.delete()`. They call repository methods.
4. **Repositories return domain entities, not raw rows.** A `ClientRepo.findById(id): Promise<Client | undefined>` returns the module's `Client` type from `domain.ts` — not the Drizzle row shape. Map at the repository boundary so domain code never sees `created_at: Date | null` quirks.
5. **Repositories receive `db` via constructor.** No module-level `import { db } from '../db'`. The composition root constructs `new ClientRepo(db)` and registers it. Tests construct `new ClientRepo(testDb)` with a transactional fixture.
6. **Migrations are generated, never hand-written first.** Workflow: edit `*.schema.ts` → run `pnpm drizzle:generate` → review the SQL diff in `drizzle/migrations/` → commit both schema change AND migration in the same PR. Never edit a migration after it ships to a deployed environment.
7. **`drizzle.config.ts` lives at `src/`** and points `schema: './server/db/schema/*'`, `out: '../drizzle/migrations'`. `dialect: 'mysql'`. Connection string comes from the typed `env` loader (`env.DATABASE_URL`).
8. **Naming: snake_case in DB, camelCase in TS.** Table column `created_at` ↔ Drizzle property `createdAt: timestamp('created_at')`. Don't break the convention to "match the legacy code" — the legacy code is what we're cleaning up.
9. **Foreign keys are explicit.** Every cross-table reference uses `references(() => otherTable.id, { onDelete: '…' })`. ON DELETE behavior is intentional and documented in the schema file's header comment.
10. **Composite indexes are named.** `index('idx_metric_value_client_metric_taken_at').on(t.clientId, t.metric, t.takenAt)`. Index names show up in `EXPLAIN` and in slow-query logs — make them findable.
11. **Transactions for multi-statement writes.** When a service needs to insert into N tables atomically, it calls `repo.withTransaction(async (tx) => { ... })`. Repositories accept an optional `tx` parameter on write methods so a service can compose multiple repo calls inside one transaction.
12. **No raw SQL strings unless absolutely necessary.** If a query genuinely cannot be expressed in Drizzle's query builder, use `sql` template tags with **typed** parameters and document why in a header comment. Then file an issue against the Drizzle version with a link.

## Design guardrails

1. **A repository per aggregate, not per table.** `ClientRepo` may touch `clients`, `client_settings`, and `client_tags` if those rows are always read/written together. A god `DbRepo` that touches every table is the legacy pattern returning under a new name.
2. **No N+1 queries.** Repositories returning lists with related data use Drizzle's `with: { ... }` (relations) or explicit `leftJoin` + manual aggregation. Document the join shape in a comment.
3. **Avoid leaking Drizzle types past the repo boundary.** Domain types live in `domain.ts`. If your service's signature contains `InferSelectModel<typeof clients>`, you've leaked the abstraction.

## Verification

- `rg "from ['\"](.*?)/db['\"]|drizzle\\(\\)|db\\.(select|insert|update|delete)\\(" src/server/modules --type ts | rg -v "/repository\\.ts:|\\.repo\\.ts:" ` returns 0 hits — only `*.repo.ts` files use the DB directly.
- `pnpm drizzle:generate` produces no diff after a clean checkout (i.e. schema and migrations are in sync).
- Every repository has a corresponding `*.repo.test.ts` that exercises happy path + at least one failure mode against an in-memory or transactional fixture.
- New cross-module SQL is rejected in code review.

## Owner persona

Senior Architect (schema design + cross-module table ownership) + Senior Engineer (repository implementation + migration generation).

## Companions

8FA-ARCH-01 (modular monolith), 8FA-ARCH-04 (composition root / DI), 8FA-NODE-05 (server testing), 8FA-DATA-01 (migration ops — to be authored).
