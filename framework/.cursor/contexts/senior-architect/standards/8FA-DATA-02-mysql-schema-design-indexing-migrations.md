# 8FA-DATA-02 — MySQL schema design, indexing, and migration best practices

**Stack:** MySQL 8 — accessed from the Node.js + TypeScript server via Drizzle ORM (`mysql2` driver)  
**Evidence:** `src/server/db/schema/`, Drizzle migration files, query patterns under `src/server/<module>/repos/`

## Intent

Ensure MySQL schemas are designed for correctness, performance, and safe evolution through disciplined migration practices.

## Rules

### Schema design

1. **Normalize first, denormalize with intent.** Start with normalized tables (3NF). Denormalize only for measured performance needs with documented trade-offs (update anomalies, storage cost).
2. **Explicit data types.** Use the smallest appropriate type: `INT` vs `BIGINT`, `VARCHAR(255)` vs `TEXT`, `DECIMAL` for money (never `FLOAT`). Document why non-obvious type choices were made.
3. **NOT NULL by default.** Columns should be `NOT NULL` with defaults unless NULL has genuine semantic meaning (e.g., "not yet set" vs "unknown"). Nullable columns complicate queries and indexing.
4. **Primary keys.** Every table must have a primary key. Prefer auto-increment `INT`/`BIGINT` for internal tables. Use UUIDs only when external visibility or distributed generation is required (they are larger and slower for InnoDB). Composite primary keys are acceptable for junction/join tables where the combination of foreign keys is the natural identifier.
5. **Foreign keys.** Use foreign key constraints for referential integrity between related tables. Cascade deletes only when the child has no meaning without the parent.
6. **Timestamps.** Include `created_at` and `updated_at` (with `DEFAULT CURRENT_TIMESTAMP` and `ON UPDATE CURRENT_TIMESTAMP`) on tables that track entity lifecycle.
7. **Character set.** Use `utf8mb4` / `utf8mb4_unicode_ci` for all text columns. Do not use `utf8` (which is `utf8mb3` and cannot store all Unicode).

### Indexing

8. **Index for query patterns.** Create indexes to support actual queries (WHERE, JOIN, ORDER BY), not speculatively. Every index has write and storage cost.
9. **Composite indexes follow column order.** The leftmost prefix rule applies. Index `(agency_id, client_id, status, created_at)` supports queries filtering by `agency_id` alone, `agency_id + client_id`, or all four — but not `status` alone. Tenant predicate columns (`agency_id`, `client_id`) are almost always the leftmost columns per **8FA-SEC-02**.
10. **Covering indexes.** For high-frequency queries, consider covering indexes that include all selected columns to avoid table lookups.
11. **No duplicate indexes.** Do not create an index on `(a)` if an index on `(a, b)` already exists. Periodically audit with `SHOW INDEX FROM`.
12. **Full-text and spatial indexes.** Use only when the query pattern requires them (search, geolocation). Do not add without Architect review.

### Migrations (Drizzle)

13. **Drizzle is the source of truth for schema.** All schema changes flow through `src/server/db/schema/*.ts` and the generated migration SQL. Hand-rolled SQL applied out-of-band is not permitted in production.
14. **Additive migrations first.** Add columns, tables, and indexes before removing old ones. Follow expand-contract pattern for breaking changes.
15. **No destructive DDL on large tables without a plan.** `ALTER TABLE` on tables with > 1M rows can lock the table. Use `pt-online-schema-change` (or the platform's online-DDL equivalent) for large tables. Document the migration strategy in the PR.
16. **Backward-compatible migrations.** The old code and new code must both work with the new schema during deployment. Do not remove columns that old code still reads. Pair multi-step migrations with a flag rollout per **8FA-DEPLOY-01**.
17. **Test migrations.** Run migrations against a copy of production data (or representative sample) on a disposable schema before applying to production. Verify rollback path. Capture `EXPLAIN ANALYZE` for the new query shape per **8FA-DATA-04**.
18. **One concern per migration.** Each migration file addresses one schema change. Do not combine unrelated alterations.
19. **Generated migrations are reviewed.** When `drizzle-kit generate` produces a migration, the SQL is read and reviewed in the PR — diffs are not auto-merged. Hand edits to a generated migration must be re-run through the generator or explicitly justified in the PR.

## Verification

- Schema changes use appropriate data types and constraints.
- New indexes support documented query patterns.
- Large-table migrations have a documented strategy (online DDL, pt-osc).
- Migrations are backward-compatible with currently deployed code.
- `created_at` / `updated_at` present on new entity tables.
- Foreign key constraints present for entity relationships (or justified omission documented in PR).
- `utf8mb4` / `utf8mb4_unicode_ci` used for text columns (no `utf8`/`latin1`).

## Companions

- **8FA-DATA-01** — single data store ownership.
- **8FA-DATA-04** — query optimization and EXPLAIN review.
- **8FA-DATA-05** — retention, archival, PII deletion (drives column choices).
- **8FA-DATA-07** — connection management and pool sizing.
- **8FA-DATA-08** — backup and restore expectations.
- **8FA-DRIZZLE-01** — Drizzle schema declarations, repo conventions, tenant predicates.
- **8FA-DEPLOY-01** — flag-gated rollout for backward-incompatible migrations.
- **8FA-SEC-02** — tenant isolation in schema (`agency_id` / `client_id` scoping).
- **8FA-SEC-04** — PII column identification and handling.
- **8FA-SEC-05** — SQL injection prevention (parameterized queries via Drizzle; `sql.raw` discipline).
