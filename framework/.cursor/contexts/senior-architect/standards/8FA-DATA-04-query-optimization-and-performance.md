# 8FA-DATA-04 — Query optimization and performance patterns

**Stack:** MySQL 8 (mysql2) via Drizzle ORM 0.44 — `src/server/db/`, `*.repo.ts` files in every module
**Evidence:** Drizzle query patterns in repos, slow-query log on staging / production, EXPLAIN output captured during PR review

## Intent

Ensure database queries are efficient, measured, and optimized systematically — not by guesswork or premature optimization. Every repo method on a hot path is a potential cluster-killer; every list endpoint is a potential pagination bug. This shard is the single place that defines "what does an acceptable query look like in 8figure?"

## Rules

1. **Measure first.** Use `EXPLAIN` (or `EXPLAIN ANALYZE` on MySQL 8) before optimizing. Do not rewrite queries without evidence of a bottleneck. The evidence — EXPLAIN output, slow-query log entry, or measured latency — belongs in the PR description.
2. **Select only needed columns.** Avoid `SELECT *`. Drizzle makes this mechanical: prefer `db.select({ id: clients.id, name: clients.name })` over `db.select().from(clients)`. Wide selects defeat covering indexes and bloat row-cache evictions.
3. **Filter early.** Push `WHERE` conditions to the source. For multi-table queries, the most selective predicate goes on the leading driving table. The first column in any composite index used by a query MUST appear in `WHERE` with an equality / range — otherwise the index is useless.
4. **Paginate unbounded result sets.** Every list query MUST have `LIMIT`. For large datasets, prefer **cursor / keyset pagination** (`WHERE id > :lastId ORDER BY id LIMIT :size`) over `OFFSET` — `OFFSET N` still reads the skipped rows.
5. **Avoid N+1 patterns.** When loading related data, use batch queries (`IN (:ids)`, JOINs, or Drizzle's relational query API with prefetched relations) rather than one query per parent row. The classic 8figure trap is a tRPC procedure that returns 50 clients and then for each client calls `repo.getLatestSignal(clientId)`.
6. **Use `EXPLAIN` for every change to a query on a > 100k-row table.** Identify full table scans, temporary tables, and filesorts. Add or adjust indexes (8FA-DATA-02) based on actual execution plans, not guesses.
7. **Slow-query log is the safety net.** Production runs with `long_query_time = 1.0` (1.0s); staging runs with `long_query_time = 0.5` for early signal. Enable `log_slow_extra` so plans land in the log. Slow-query log entries that include the request's correlation ID (8FA-OBS-01) MUST be triaged by the owning module's engineer within the next sprint.
8. **Parameterized queries — always.** Drizzle parameterizes by default. Hand-built `sql\`...\`\` template fragments MUST use the `${param}` placeholder form, never string concatenation. SQL string concatenation is a 8FA-SEC-05 injection ticket and a code-review block.
9. **Transaction scope.** Keep transactions short. Do not hold a transaction open across an outbound HTTP call, an LLM call, an external partner API, or a user-facing wait. Lock contention kills throughput and produces "phantom" cron failures. Long multi-step writes use the outbox pattern (8FA-INTEGRATIONS-01 rule 3).
10. **Read replicas where they exist.** When a read replica is provisioned, route read-only repo methods (analytics queries, large dashboard fetches) at it via the connection-router pattern in 8FA-DATA-07. Be explicit about replication-lag tolerance for the calling use case.
11. **Per-statement timeouts.** Every repo call goes through Drizzle with an `AbortSignal.timeout(...)` (8FA-NODE-06 rule 11) sized to the calling context — interactive procedures: 5 s default; background jobs: 60 s default. Never let a single query block a worker indefinitely.

## Hot-path queries — extra discipline

A "hot-path" query is any query in:

- A `query` or `mutation` tRPC procedure called more than ~10× per session (dashboard, headline metrics, navigation rails).
- A cron / agent / signal that fans out across all agencies or all clients.
- A webhook handler or its downstream worker.

Hot-path queries get extra scrutiny:

- EXPLAIN output captured in the PR.
- Index supporting the query named in the PR description (and verified to exist via 8FA-DATA-02).
- A worst-case load assumption documented (e.g. "tested against the largest agency by client count, p95 still < 100 ms").

## Verification (PR-reviewable)

- [ ] Slow queries (> 1 s in dev / staging) have been analyzed with EXPLAIN; output is in the PR.
- [ ] No `SELECT *` (or Drizzle equivalent of "select all columns") in production code paths.
- [ ] Every list endpoint has `LIMIT` and prefers keyset pagination over `OFFSET` on large tables.
- [ ] No SQL string concatenation; all dynamic SQL is parameterized.
- [ ] Hot-path queries name the supporting index in the PR description.
- [ ] No transaction held across a network call (HTTP, LLM, partner API, queue dispatch).
- [ ] Per-statement timeout set via `AbortSignal.timeout(...)` (8FA-NODE-06).
- [ ] If a read replica exists and the query is read-only and tolerant of lag, the repo routes the call to the replica (8FA-DATA-07).

## Companions

- **8FA-DRIZZLE-01** — Drizzle repo idioms; SQL never lives outside `*.repo.ts`.
- **8FA-DATA-02** — MySQL schema, indexing, named composite indexes that hot-path queries depend on.
- **8FA-DATA-07** — connection management, pool tuning, read replica routing.
- **8FA-NODE-06** — `AbortSignal.timeout(...)` for per-statement deadlines, bounded concurrency for batch reads.
- **8FA-OBS-01** — correlation ID annotation in queries so slow-log lines join back to procedures.
- **8FA-SEC-05** — SQL injection prevention.
- **8FA-INTEGRATIONS-01** — outbox / advisory locks for long-running writes that would otherwise hold a transaction.
- **8FA-QS-01** — verification evidence (EXPLAIN output is a required evidence type for hot-path changes).
- **8FA-QS-07** — performance regression testing for repeatable measurement.
