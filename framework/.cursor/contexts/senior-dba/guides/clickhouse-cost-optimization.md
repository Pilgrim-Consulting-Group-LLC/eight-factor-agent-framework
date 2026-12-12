# ClickHouse Query Cost Optimization

> **Status:** canonical
> **Last updated:** 2026-04-25
> **Owner:** DBA
> **Applies to:** All ClickHouse queries written via Waddler (`@drizzle-team/waddler`)

This document is the reference for writing efficient ClickHouse queries. Apply the checklist at the bottom before shipping any ClickHouse reader into production. For query syntax, see `skills/waddler-clickhouse/SKILL.md`.

---

## Background: how ClickHouse reads data

ClickHouse stores columns as separate files on disk, sorted by the `ORDER BY` key. It uses a **sparse primary index** — one index entry per 8 192 rows (one granule). When you run a query:

1. ClickHouse reads the sparse index to find which granules *might* contain matching rows
2. It decompresses only the column files listed in `SELECT`
3. It applies `PREWHERE` to filter rows before loading remaining columns
4. It applies `WHERE` to further filter

**Cost = granules read × columns read × decompression time.** Every optimization below reduces one of these three factors.

---

## Rule 1 — Partition pruning (highest impact)

Every 8figure ClickHouse table is partitioned by `toYYYYMM(<date_column>)`. Without a filter on the partition column, ClickHouse reads **every partition**. Always filter on the partition column in `PREWHERE`.

```sql
-- ✅ Partition-pruned: only scans months between from and to
SELECT agencyId, clientId, metricKey, metricValue, periodStart
FROM metric_snapshots
PREWHERE toYYYYMM(periodStart) BETWEEN toYYYYMM(toDate('2025-01-01'))
                                    AND toYYYYMM(toDate('2025-12-31'))
WHERE agencyId  = 42
  AND clientId  = 1234
  AND periodStart >= '2025-01-01'
  AND periodStart <= '2025-12-31'

-- ❌ Full-table scan: reads every partition
SELECT agencyId, clientId, metricKey, metricValue, periodStart
FROM metric_snapshots
WHERE agencyId = 42
  AND clientId = 1234
```

**Rule:** For any query with a time range, put `PREWHERE toYYYYMM(<date_col>) BETWEEN ...` first.

For point-in-time queries (last 30 days), use a relative expression:

```sql
PREWHERE toYYYYMM(periodStart) >= toYYYYMM(today() - INTERVAL 30 DAY)
WHERE periodStart >= today() - INTERVAL 30 DAY
```

---

## Rule 2 — Use the ORDER BY index (tenant keys first)

All 8figure tables follow `ORDER BY (clientId, <date_column>)` or `ORDER BY (agencyId, clientId, <date_column>)`. ClickHouse's sparse index is keyed on this ORDER BY — filtering on leading columns eliminates the most granules.

```sql
-- ✅ Uses sparse index: clientId eliminates most granules immediately
WHERE agencyId  = 42
  AND clientId  = 1234
  AND periodStart >= '2025-01-01'

-- ❌ Missing tenant keys: sparse index cannot skip granules efficiently
WHERE platform  = 'google_ads'
  AND periodStart >= '2025-01-01'
```

**Rule:** Always put `agencyId` and `clientId` filters in `WHERE`. These are the leading ORDER BY columns — they do most of the index work.

---

## Rule 3 — PREWHERE before WHERE

`PREWHERE` is ClickHouse-specific. It runs before full column loading:
1. Load only the `PREWHERE` column(s) from disk
2. Eliminate rows that do not match
3. Load the remaining `SELECT` and `WHERE` columns only for surviving rows

Use `PREWHERE` for secondary date/range filters that reduce the result set significantly. Use `WHERE` for tenant keys (which already benefit from the index) and other exact-match filters.

```sql
-- ✅ Efficient: PREWHERE eliminates rows before loading text column
SELECT agencyId, clientId, text, messageTs
FROM slack_messages
PREWHERE toYYYYMM(messageTs) BETWEEN toYYYYMM('2025-01-01') AND toYYYYMM('2025-03-31')
WHERE agencyId = 42
  AND clientId = 1234
  AND isAtRisk = 1

-- ✅ Correct ordering: partition prewhere → WHERE tenant + scalar filters
```

**Do not** put tenant keys (`agencyId`, `clientId`) in `PREWHERE` — they already use the sparse index via ORDER BY and gain nothing from PREWHERE.

---

## Rule 4 — Never SELECT *

ClickHouse stores each column as a separate compressed file. `SELECT *` forces decompression of every column file in the table.

```sql
-- ❌ Reads every column, including large text fields like slack_messages.text
SELECT * FROM slack_messages WHERE clientId = 1234

-- ✅ Reads only the three needed columns
SELECT agencyId, clientId, sentiment, messageTs
FROM slack_messages
WHERE agencyId = 42
  AND clientId = 1234
```

**Rule:** Always name the columns you need. The production pattern is to name every column in the Waddler row interface and list them explicitly.

---

## Rule 5 — LowCardinality for enum-like columns

`LowCardinality(String)` stores a dictionary of distinct values and encodes the column as integer indices. Filtering on a `LowCardinality` column compares integers rather than strings — significantly faster for high-frequency GROUP BY and WHERE on columns like `platform`, `metricKey`, `sentiment`, `granularity`.

```sql
-- platform is LowCardinality(String) — comparison is integer-based
WHERE platform = 'google_ads'   -- fast
GROUP BY platform               -- dictionary compression, fast

-- Use LowCardinality for columns with < 10 000 distinct values
-- Do NOT use it for: slack_messages.text, any free-form URL, any UUID
```

Columns declared `LowCardinality` in the DDL (see `implementation-plan.md`):
- `metric_snapshots`: `platform`, `metricKey`, `dimensionKey`, `granularity`
- `slack_messages`: `senderType`, `sentiment`
- `keyword_ranking_history`: none (all high-cardinality)

---

## Rule 6 — Prefer ClickHouse aggregate functions

Use ClickHouse-native aggregate functions instead of wrapping standard SQL in `CASE WHEN` or `IF`:

| Avoid | Prefer | Reason |
|-------|--------|--------|
| `SUM(IF(condition, value, 0))` | `sumIf(value, condition)` | ClickHouse-native, fewer allocations |
| `COUNT(IF(condition, 1, NULL))` | `countIf(condition)` | |
| `AVG(IF(condition, value, NULL))` | `avgIf(value, condition)` | |
| `MAX(IF(condition, value, NULL))` | `maxIf(value, condition)` | |

```sql
-- ✅ Preferred
SELECT
  countIf(sentiment = 'positive') AS positiveCount,
  countIf(isAtRisk = 1)           AS atRiskCount,
  sumIf(toFloat64(metricValue), metricKey = 'revenue') AS totalRevenue
FROM metric_snapshots
PREWHERE toYYYYMM(periodStart) >= toYYYYMM(today() - INTERVAL 90 DAY)
WHERE agencyId = 42
  AND clientId = 1234

-- ❌ Less efficient
SELECT
  COUNT(IF(sentiment = 'positive', 1, NULL)) AS positiveCount
```

---

## Rule 7 — Time bucketing functions

Use ClickHouse date functions in GROUP BY — never format dates as strings before grouping:

| Purpose | Function | Example |
|---------|---------|--------|
| Group by calendar month | `toStartOfMonth(date)` | `GROUP BY toStartOfMonth(periodStart)` |
| Group by ISO week | `toStartOfWeek(date)` | `GROUP BY toStartOfWeek(messageTs)` |
| Group by day | `toDate(datetime)` | `GROUP BY toDate(messageTs)` |
| Display as 'YYYY-MM-DD' | `toString(toStartOfMonth(...))` | In SELECT only, not GROUP BY |
| Month number for BETWEEN | `toYYYYMM(date)` | `PREWHERE toYYYYMM(periodStart) BETWEEN ...` |

```sql
-- ✅ Correct: group by ClickHouse date object, select as string
SELECT
  toString(toStartOfMonth(periodStart)) AS month,
  metricKey,
  sum(toFloat64(metricValue))           AS total
FROM metric_snapshots
PREWHERE toYYYYMM(periodStart) BETWEEN toYYYYMM('2025-01-01') AND toYYYYMM('2025-12-31')
WHERE agencyId = 42
  AND clientId = 1234
GROUP BY toStartOfMonth(periodStart), metricKey
ORDER BY month ASC
```

---

## Rule 8 — Avoid JOINs

ClickHouse JOINs load the entire right-hand table into memory. 8figure ClickHouse tables are **denormalised by design** — every migrated table carries `agencyId`, `clientId`, `platform`, and all descriptive columns it needs. There are no FK relationships between ClickHouse tables.

If you think you need a JOIN:
1. Check whether the right-hand data can be included in the INSERT (denormalise at write time)
2. If the right-hand data is a small lookup (< 1 000 rows), use a ClickHouse `IN` subquery or pass the values as a Waddler array parameter

```sql
-- ✅ Correct: no JOIN needed — clientId is in every table
SELECT agencyId, clientId, score, tier, evaluatedAt
FROM client_health_snapshots
WHERE agencyId = 42
  AND clientId = 1234
ORDER BY evaluatedAt DESC
LIMIT 1

-- ❌ Never: JOIN with MySQL data at query time
-- JOIN clients c ON c.id = chs.clientId  -- MySQL table in ClickHouse query!
```

---

## Rule 9 — Always LIMIT exploratory queries

ClickHouse has no implicit row limit. An exploratory query without LIMIT can scan millions of rows.

```sql
-- ✅ Always LIMIT in exploratory / diagnostic queries
SELECT * FROM metric_snapshots
WHERE agencyId = 42 AND clientId = 1234
ORDER BY periodStart DESC
LIMIT 100

-- Production queries with aggregation don't need LIMIT (result is already small)
-- Production queries with known small result sets (single client, last 30 days) are OK without LIMIT
```

---

## Rule 10 — Array parameters for IN clauses

Waddler supports array parameters. Pass arrays as `${}` values — never construct an `IN (1,2,3)` string manually:

```sql
-- ✅ Safe: Waddler parameterises the array
const metricKeys = ['revenue', 'ad_spend', 'roas'];
const rows = await analytics.query<MetricSnapshotRow>`
  SELECT agencyId, clientId, metricKey, metricValue, periodStart
  FROM metric_snapshots
  PREWHERE toYYYYMM(periodStart) >= toYYYYMM(toDate(${from}))
  WHERE agencyId  = ${agencyId}
    AND clientId  = ${clientId}
    AND metricKey IN (${metricKeys})
`;

-- ❌ Never: string interpolation
const keys = metricKeys.join("','");
const raw = `WHERE metricKey IN ('${keys}')`;  // SQL injection risk
```

---

## Diagnosing query cost

### EXPLAIN PLAN

Before shipping a new query, run `EXPLAIN PLAN` to see estimated granule reads:

```sql
EXPLAIN PLAN
SELECT agencyId, clientId, metricKey, sum(toFloat64(metricValue)) AS total
FROM metric_snapshots
PREWHERE toYYYYMM(periodStart) BETWEEN toYYYYMM('2025-01-01') AND toYYYYMM('2025-12-31')
WHERE agencyId = 42
  AND clientId = 1234
GROUP BY agencyId, clientId, metricKey;
```

Relevant output line: `Granules: N`. Target: fewer than 100 granules for a production time-range query on a well-indexed table. If granule count is in the thousands, re-check Rules 1, 2, and 3.

### Actual rows read (post-run profiling)

After running a query in the ClickHouse CLI (`ch-local`), check the summary output:

```
1 rows in set. Elapsed: 0.005 sec. Processed 8.19 thousand rows, 65.54 KB (1.59 million rows/s., 12.72 MB/s.)
```

For production profiling via `system.query_log`:

```sql
SELECT
  query_id,
  read_rows,
  read_bytes,
  result_rows,
  memory_usage,
  query_duration_ms,
  query
FROM system.query_log
WHERE type          = 'QueryFinish'
  AND event_time   >= now() - INTERVAL 1 HOUR
  AND databases    LIKE '%F8%'
ORDER BY query_duration_ms DESC
LIMIT 20;
```

Key columns:
- `read_rows` — rows read from disk before filtering (lower is better)
- `read_bytes` — bytes decompressed (lower is better)
- `query_duration_ms` — wall time (target < 100ms for dashboard queries)
- `memory_usage` — peak RAM for this query (watch for GROUP BY queries with high cardinality)

---

## Rule 11 — Table engine selection: MergeTree vs ReplacingMergeTree

Plain `MergeTree` is append-only with no deduplication. If the same logical row is re-inserted (upsert pattern on the write side), duplicate rows accumulate silently. Aggregations will **overcount**.

Use `ReplacingMergeTree(<version_col>)` for any table whose write path uses upsert semantics (MySQL `ON DUPLICATE KEY UPDATE`, Drizzle `.onDuplicateKeyUpdate()`, or any re-computation that overwrites a previous row):

| Table | Write pattern | Correct engine |
|-------|--------------|----------------|
| `metric_snapshots` | Cron re-inserts same `(clientId, platform, metricKey, periodStart)` every 30 min | `ReplacingMergeTree(fetchedAt)` |
| `keyword_ranking_history` | Upserts on `(clientId, keyword, recordedAt)` | `ReplacingMergeTree(createdAt)` |
| `slack_messages` | Sentiment analysis re-inserts updated rows | `ReplacingMergeTree(createdAt)` |
| `slack_sentiment_snapshots` | Weekly recalculation overwrites | `ReplacingMergeTree(createdAt)` |
| `klaviyo_snapshots` | Weekly recalculation overwrites | `ReplacingMergeTree(createdAt)` |
| `client_health_snapshots` | Append-only history — new row per evaluation | `MergeTree` ✅ |
| `alert_history` | Append-only audit log | `MergeTree` ✅ |
| `notification_log` | Append-only audit log | `MergeTree` ✅ |
| `mcp_usage_log` | Append-only audit log | `MergeTree` ✅ |

`ReplacingMergeTree` merges in the background — queries immediately after INSERT may still see duplicates. Use `FINAL` to force deduplication at read time when freshness is critical:

```sql
SELECT agencyId, clientId, metricKey, metricValue, periodStart
FROM metric_snapshots FINAL
PREWHERE toYYYYMM(periodStart) >= toYYYYMM(today() - INTERVAL 30 DAY)
WHERE clientId = ${clientId}
  AND platform = ${platform}
```

> **Note:** `FINAL` reads are slower (forces merge). Use it for correctness-critical reads (e.g. latest churn score, last fetched value). Omit for aggregate trend queries where a small percentage of duplicates is acceptable.

---

## Rule 12 — ORDER BY lead column: clientId vs agencyId

The first column in `ORDER BY` is the most powerful for granule elimination. All 8figure tables include both `agencyId` and `clientId` — but the actual application queries frequently filter on `clientId` alone without `agencyId`.

**If a query includes `clientId` but not `agencyId`, and `agencyId` is the ORDER BY lead, the sparse index cannot skip granules for `clientId`. It must scan all granules within the partition.**

Audit the actual query filters for each table before choosing the ORDER BY lead:

| Table | Queries filter on `agencyId`? | Queries filter on `clientId`? | Correct ORDER BY lead |
|-------|------------------------------|-------------------------------|----------------------|
| `metric_snapshots` | ❌ watchdog/churnScoring queries skip it | ✅ always | `clientId` first |
| `keyword_ranking_history` | ❌ | ✅ always | `clientId` first |
| `slack_messages` | ❌ intelligence queries skip it | ✅ always | `clientId` first |
| `client_health_snapshots` | ❌ | ✅ always | `clientId` first |
| `slack_sentiment_snapshots` | ❌ | ✅ always | `clientId` first |
| `klaviyo_snapshots` | ❌ | ✅ always | `clientId` first |
| `alert_history` | ✅ primary filter | optional secondary | `agencyId` first ✅ |
| `notification_log` | ✅ | ✅ | either; `clientId` preferred |
| `mcp_usage_log` | ✅ primary filter | ❌ | `agencyId` first ✅ |

> **Deferred:** The current DDL uses `(agencyId, clientId, ...)` for all tables. Correcting the ORDER BY lead for per-client tables is tracked as a deferred DDL improvement (requires table recreation — see migration procedure below).

---

## DDL migration procedure (changing engine or ORDER BY)

ClickHouse does not support `ALTER TABLE ... MODIFY ENGINE` or changing `ORDER BY` on an existing MergeTree family table. Changes require table recreation:

```sql
-- Step 1: Create the new version alongside the existing table
CREATE TABLE metric_snapshots_v2 (
  clientId   Int32   NOT NULL,
  agencyId   Int32   NOT NULL,
  -- ... rest of columns ...
)
ENGINE = ReplacingMergeTree(fetchedAt)
PARTITION BY toYYYYMM(periodStart)
ORDER BY (clientId, agencyId, platform, metricKey, periodStart);

-- Step 2: Backfill with deduplication (keep latest row per logical key)
INSERT INTO metric_snapshots_v2
SELECT * FROM metric_snapshots
ORDER BY fetchedAt DESC
LIMIT 1 BY clientId, agencyId, platform, metricKey, periodStart;

-- Step 3: Verify row counts are acceptable
SELECT count() FROM metric_snapshots;
SELECT count() FROM metric_snapshots_v2;

-- Step 4: Atomic rename
RENAME TABLE metric_snapshots TO metric_snapshots_old,
             metric_snapshots_v2 TO metric_snapshots;

-- Step 5: Verify application reads/writes against the new table, then drop the old one
DROP TABLE metric_snapshots_old;
```

The `BufferedAnalyticsAdapter` and `shadowInsert` fire-and-forget pattern mean application code requires **no changes** when the table structure is swapped — only the DDL migration script changes.

---

## Deferred DDL improvements (tracked, not yet applied)

These improvements were identified in the 2026-04-25 schema analysis. Each requires table recreation (see procedure above). Apply in priority order:

| Priority | Table | Change | Risk if deferred |
|----------|-------|--------|-----------------|
| Critical | `metric_snapshots` | `ReplacingMergeTree(fetchedAt)` | Cron runs accumulate duplicate rows — aggregations overcount |
| Critical | `keyword_ranking_history` | `ReplacingMergeTree(createdAt)` | Upsert path creates duplicates |
| Critical | `slack_messages` | `ReplacingMergeTree(createdAt)` | Sentiment updates create duplicates |
| Critical | `slack_sentiment_snapshots` | `ReplacingMergeTree(createdAt)` | Weekly recalc creates duplicates |
| High | `metric_snapshots` | `ORDER BY (clientId, agencyId, platform, metricKey, periodStart)` | Watchdog queries scan all agencies |
| High | `keyword_ranking_history` | `ORDER BY (clientId, agencyId, keyword, recordedAt)` | All readers skip index |
| High | `slack_messages` | `ORDER BY (clientId, agencyId, channelId, messageTs)` | All readers skip index |
| High | `client_health_snapshots` | `ORDER BY (clientId, agencyId, evaluatedAt)` | All readers skip index |
| High | `slack_sentiment_snapshots` | `ORDER BY (clientId, agencyId, weekStart)` | All readers skip index |
| High | `klaviyo_snapshots` | `ORDER BY (clientId, agencyId, weekStart)` | All readers skip index |
| High | `metric_snapshots` | `Float64` instead of `Decimal(20,4)` for `metricValue` | Half bytes, faster arithmetic |
| Medium | `metric_snapshots` | `LowCardinality(String)` for `dimensionKey` (remove Nullable wrapper) | Not recommended by ClickHouse docs |
| Medium | `slack_messages` | `LowCardinality(String)` for `channelId` and `sentiment` | Missing dictionary compression |
| Medium | `alert_history` | `clientId` excluded from ORDER BY — Nullable(Int32) cannot be used as ORDER BY key without `allow_nullable_key`; clientId filter scans within agency+time window (acceptable given low alert volumes) | Nullable key constraint |
| Low | `slack_sentiment_snapshots`, `klaviyo_snapshots` | `weekStart Date` not `DateTime` | 4 bytes/row wasted |
| Low | `notification_log` | `LowCardinality` for `triggerType`, `channel` | Minor compression |

---

## Query efficiency checklist

Run through this before shipping any ClickHouse reader:

| # | Check | Pass condition |
|---|-------|---------------|
| 1 | Partition pruning | `PREWHERE toYYYYMM(<date_col>) BETWEEN ...` present on any time-range query |
| 2 | Tenant keys in WHERE | `AND clientId = ${clientId}` present; `AND agencyId = ${agencyId}` present if table is `alert_history` or `mcp_usage_log` |
| 3 | No SELECT * | All returned columns explicitly listed |
| 4 | PREWHERE before WHERE | Secondary range filters in PREWHERE, tenant/scalar in WHERE |
| 5 | LowCardinality columns used for filtering | Platform, metricKey, sentiment etc. compared against string literals (type will use dictionary) |
| 6 | Aggregate functions | `sumIf`, `countIf`, `avgIf` used instead of `SUM(IF(...))` |
| 7 | Time buckets | `toStartOfMonth`, `toStartOfWeek`, `toDate` used in GROUP BY (not string formatting) |
| 8 | No JOINs | Query accesses only one ClickHouse table (or IN subquery if needed) |
| 9 | LIMIT present | Exploratory / paginated queries have a LIMIT clause |
| 10 | No string interpolation | All values in `${}` tag positions (never inside the SQL string literal) |
| 11 | EXPLAIN PLAN run | Granule count < 100 for production time-range queries |
| 12 | Isolation test exists | `analytics-isolation.test.ts` covers this table |
| 13 | Engine correct | Tables with upsert write semantics use `ReplacingMergeTree`; audit-only appends use `MergeTree` |
| 14 | ORDER BY lead verified | Confirmed the leading ORDER BY column matches the primary filter column in actual queries |

---

## Common anti-patterns

| Anti-pattern | Problem | Correct approach |
|-------------|---------|-----------------|
| `WHERE toYear(periodStart) = 2025` | Does not use PREWHERE partition pruning | `PREWHERE toYYYYMM(periodStart) BETWEEN 202501 AND 202512` |
| `SELECT *, count(*)` | Reads all columns + count | `SELECT count() FROM ...` (no column load at all) |
| `WHERE toString(metricKey) = 'revenue'` | Wrapping LowCardinality in function disables dictionary | `WHERE metricKey = 'revenue'` |
| `ORDER BY rand() LIMIT 10` | Full table scan to randomise | Add WHERE filters first to reduce the scan set |
| `GROUP BY clientId, toString(periodStart)` | String conversion in GROUP BY is slow | `GROUP BY clientId, toStartOfMonth(periodStart)` |
| `WHERE periodStart LIKE '2025%'` | String LIKE on Date column forces type cast | `WHERE toYear(periodStart) = 2025` with PREWHERE |
