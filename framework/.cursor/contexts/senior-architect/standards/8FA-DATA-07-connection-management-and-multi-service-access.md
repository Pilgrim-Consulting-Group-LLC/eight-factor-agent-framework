# 8FA-DATA-07 — Database connection management and access patterns

**Stack:** MySQL 8 — accessed from the Node.js + TypeScript server (Express + tRPC) and from auxiliary processes (scripts, agent / cron runners, integration workers) via Drizzle ORM (`mysql2` driver)
**Evidence:** Drizzle/mysql2 pool configuration, server bootstrap (`src/server/_core/db/`), production connection limits

## Intent

Prevent connection exhaustion, leaked connections, and query timeouts when the server, scripts, agents, and integration workers all access the same MySQL instance(s). Each runtime has different connection lifecycle characteristics that must be managed explicitly through the shared `mysql2` pool wired into Drizzle.

## Rules

### Connection pooling per process

1. **One pool per process.** The Express + tRPC server creates a single `mysql2` pool at boot and hands it to Drizzle, which is then exposed via `AppContext` (8FA-ARCH-04). Application code MUST NOT instantiate ad-hoc connections or pools.
2. **Sized to concurrency, not optimism.** Configure `connectionLimit` based on this process's expected concurrent in-flight tRPC procedures and background jobs, plus headroom — not on `max_connections` minus a guess. Default starting point: server `connectionLimit = 10–20`; raise only with evidence (saturation events, queue waits).
3. **Scripts and one-shot jobs.** CLI scripts and migration runners create a small pool (e.g., `connectionLimit = 2–5`) and `await pool.end()` before exiting. They MUST NOT borrow the long-running server's pool.
4. **Agent / cron / integration workers.** Long-running workers follow the same per-process pool pattern as the server, with `connectionLimit` sized to their internal concurrency (often lower than the server, e.g., 5–10).
5. **No pool sharing across processes.** Each Node process owns its own pool. Multi-process deployments multiply per-process `connectionLimit` to compute the total — that total must fit within the database budget (rule 6).

### Connection limits and budgeting

6. **Know the global limit.** MySQL `max_connections` is shared across every process that talks to it. Document the allocation per process type so that one process cannot starve another or the database itself.
7. **Budget connections per process type.** Assign a maximum connection count per process type and enforce it via `mysql2` pool configuration:

   | Process type | MySQL budget (example, per instance) |
   |--------------|--------------------------------------|
   | Express + tRPC server | 10–20 |
   | Agent / cron runner | 5–10 |
   | Integration worker | 5–10 |
   | One-shot script / migration | 2–5 |

   Adjust based on actual `max_connections`, instance count, and observed utilization. The point is to have *a* budget that sums to less than `max_connections`, not a specific number.

8. **Monitor connection usage.** Track `SHOW STATUS LIKE 'Threads_connected'` and the pool's own metrics (in-use, queued, wait time). Alert when usage exceeds 80% of allocated budget or when pool wait time crosses a meaningful threshold.

### Timeouts

9. **Set query-level timeouts.** Every query must have a maximum execution time to prevent runaway queries from holding connections and degrading other operations. Use `max_execution_time` (e.g., `SELECT /*+ MAX_EXECUTION_TIME(5000) */ ...`) for interactive queries and a higher cap for documented batch paths. Cancellation should propagate via `AbortSignal` per **8FA-NODE-06**.
10. **Set connection-acquire timeouts.** Configure `mysql2` pool `acquireTimeout` (or the equivalent) so a request fails fast if it cannot get a connection rather than queueing indefinitely. Surface the failure as a clean tRPC error per **8FA-NODE-03**.
11. **Set idle timeouts.** Connections idle beyond the pool's `idleTimeout` / MySQL's `wait_timeout` should be closed and returned to the pool. Stale connections that survive server-side timeout produce "server has gone away" errors — handle them by retrying once with a fresh connection.

### Read replicas (when used)

12. **Route read-heavy queries to a read replica when one exists.** Configure a separate Drizzle instance / pool pointing to the replica endpoint and expose it on `AppContext` as a distinct dependency (e.g., `db.readonly`). Be aware of replication lag — do not read from the replica immediately after a write that the user is expected to see.
13. **Tag read vs write explicitly.** Use the explicit `db.readonly` handle (or a documented `readOnly: true` predicate at the repo layer) — do not rely on engineers remembering to pick the right pool.

### Graceful shutdown

14. **Drain on `SIGTERM`.** The server, agent runner, and integration worker must stop accepting new work, wait for in-flight queries, then call `pool.end()` before exiting (per **8FA-NODE-06** rule 10).

## Verification

- A single shared pool exists per process; no ad-hoc `createConnection` calls.
- `connectionLimit` is set explicitly and the per-instance × instance-count total fits within `max_connections`.
- Query and acquire timeouts are configured.
- Read replica routing (when present) goes through a distinct `AppContext` handle.
- Connection / pool metrics are observable (8FA-OBS-01); alerts exist for saturation.
- Scripts close their pool before exit; long-running processes close theirs on `SIGTERM`.

## Companions

- **8FA-DATA-01** — single data store ownership.
- **8FA-DATA-02** — schema design and indexing (drives query cost).
- **8FA-DATA-04** — query optimization and EXPLAIN review.
- **8FA-DATA-08** — backup and restore (replica vs primary impact).
- **8FA-DRIZZLE-01** — Drizzle repo conventions.
- **8FA-NODE-04** — typed env loader (DB credentials and pool sizing live here).
- **8FA-NODE-06** — async patterns, timeouts, graceful shutdown.
- **8FA-ARCH-04** — composition root (where the pool is built and shared via `AppContext`).
- **8FA-OBS-01** — pool / connection metrics and alerting.
- **8FA-SEC-08** — secrets management for database credentials.
