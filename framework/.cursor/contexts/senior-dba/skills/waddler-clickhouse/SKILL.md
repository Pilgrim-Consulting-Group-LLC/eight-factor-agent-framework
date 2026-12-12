# Skill: waddler-clickhouse

## Purpose

Write, explain, and review ClickHouse queries using **Waddler** (`@drizzle-team/waddler`) — the official Drizzle-team SQL client for ClickHouse. This skill is the DBA's authoritative reference for all ClickHouse query work in the 8figure codebase.

> Drizzle ORM does **not** support ClickHouse natively. Waddler is the correct client.
> Install: `pnpm add waddler @clickhouse/client`
> Docs: https://waddler.drizzle.team/docs/clickhouse

---

## When to use

- "Write a ClickHouse query for X"
- "How do I query metric_snapshots from ClickHouse?"
- "How do I batch insert into ClickHouse?"
- "What does the AnalyticsDbPort query method look like?"
- "Is this ClickHouse query safe / tenant-scoped?"
- "How do I set up the Waddler client?"

---

## Waddler fundamentals

Waddler uses **tagged template literals**. Every `${}` placeholder is automatically parameterised — ClickHouse never sees the raw value as part of the SQL string. This is the equivalent of Drizzle's parameterised queries for MySQL.

```ts
// ✅ Safe — value is parameterised
const rows = await ch<MyRow>`SELECT * FROM my_table WHERE clientId = ${clientId}`;

// ❌ Never do this — string interpolation breaks parameterisation
const rows = await ch<MyRow>(`SELECT * FROM my_table WHERE clientId = ${clientId}`);
```

---

## Step-by-step

### Step 1 — Confirm the table is in ClickHouse

ClickHouse tables are defined in DDL files under `docs/features/refactor-04-persistence-layer/implementation-plan.md` §1.3–§1.4. These are the migrated tables: `metric_snapshots`, `keyword_ranking_history`, `slack_messages`, `client_health_snapshots`, `slack_sentiment_snapshots`, `klaviyo_snapshots`, `alert_history`, `notification_log`, `mcp_usage_log`. All other tables remain in MySQL — use the `query-analysis` skill for those.

### Step 2 — Confirm column names

ClickHouse column names are `camelCase` (see `guides/naming-standards.md`). Confirm against the DDL in `implementation-plan.md` before writing a query.

### Step 3 — Write the query

Follow the patterns below. Always include both `agencyId` AND `clientId` in WHERE.

### Step 4 — Audit the query

Run through the query efficiency checklist in `guides/clickhouse-cost-optimization.md` before shipping any reader that runs in production.

---

## Client instantiation

The Waddler client is instantiated once in `src/server/modules/_core/analytics.clickhouse.adapter.ts` and accessed through `AppContext.analytics`. Engineers should **not** instantiate a separate `ch` client — call through the port.

For DBA diagnostic work and scripts, a standalone client looks like:

```ts
import { clickhouse } from 'waddler';

const ch = clickhouse({
  url: process.env.CLICKHOUSE_URL!,          // https://host:8443
  username: process.env.CLICKHOUSE_USERNAME!, // default: 'default'
  password: process.env.CLICKHOUSE_PASSWORD!,
  database: process.env.CLICKHOUSE_DATABASE!, // 'F8' locally, '8figure' in Cloud
});
```

For local development (`ch-local`):
```ts
const ch = clickhouse({
  url: 'http://127.0.0.1:8123',
  username: 'default',
  password: '',
  database: 'F8',
});
```

---

## Query patterns

### TypeScript row interfaces

Define a row interface for every table before writing queries. Column names match the DDL exactly (camelCase):

```ts
// Always define the row type first
interface MetricSnapshotRow {
  agencyId: number;
  clientId: number;
  platform: string;
  metricKey: string;
  metricValue: number;        // Decimal(20,4) comes back as string — cast in app layer
  periodStart: string;        // Date comes back as 'YYYY-MM-DD'
  periodEnd: string;
  granularity: string;
  fetchedAt: string;
}
```

> **Type coercion note:** ClickHouse returns `Decimal` as string, `Date` as `'YYYY-MM-DD'`, `DateTime` as `'YYYY-MM-DD HH:MM:SS'`. Cast in the application layer if you need `number` or `Date`. Nullable columns come back as the value or `null`.

---

### SELECT — time-range aggregation (most common pattern)

```ts
import type { AnalyticsDbPort } from '../_core/analytics.port';

// Fetch all metric snapshots for a client in a date range
async function getMetricSnapshots(
  analytics: AnalyticsDbPort,
  agencyId: number,
  clientId: number,
  platform: string,
  from: string,    // 'YYYY-MM-DD'
  to: string,      // 'YYYY-MM-DD'
): Promise<MetricSnapshotRow[]> {
  return analytics.query<MetricSnapshotRow>`
    SELECT
      agencyId,
      clientId,
      platform,
      metricKey,
      metricValue,
      periodStart,
      periodEnd,
      granularity
    FROM metric_snapshots
    PREWHERE toYYYYMM(periodStart) BETWEEN toYYYYMM(toDate(${from})) AND toYYYYMM(toDate(${to}))
    WHERE agencyId   = ${agencyId}
      AND clientId   = ${clientId}
      AND platform   = ${platform}
      AND periodStart >= ${from}
      AND periodEnd   <= ${to}
    ORDER BY periodStart ASC
  `;
}
```

Key structure:
- `PREWHERE` on the partition column first (partition pruning)
- `WHERE` narrows further with tenant keys (index utilisation)
- Never `SELECT *`

---

### SELECT — aggregated metrics by time bucket

```ts
interface MetricSummaryRow {
  month: string;
  metricKey: string;
  totalValue: string;   // Decimal as string
  dataPoints: number;
}

async function getMonthlyMetricSummary(
  analytics: AnalyticsDbPort,
  agencyId: number,
  clientId: number,
  platform: string,
  metricKeys: string[],
  from: string,
  to: string,
): Promise<MetricSummaryRow[]> {
  return analytics.query<MetricSummaryRow>`
    SELECT
      toString(toStartOfMonth(periodStart)) AS month,
      metricKey,
      sum(toFloat64(metricValue))           AS totalValue,
      count()                               AS dataPoints
    FROM metric_snapshots
    PREWHERE toYYYYMM(periodStart) BETWEEN toYYYYMM(toDate(${from})) AND toYYYYMM(toDate(${to}))
    WHERE agencyId  = ${agencyId}
      AND clientId  = ${clientId}
      AND platform  = ${platform}
      AND metricKey IN (${metricKeys})
    GROUP BY month, metricKey
    ORDER BY month ASC, metricKey ASC
  `;
}
```

---

### SELECT — single latest row

```ts
interface LatestHealthRow {
  agencyId: number;
  clientId: number;
  score: number;
  tier: string;
  evaluatedAt: string;
}

async function getLatestHealthSnapshot(
  analytics: AnalyticsDbPort,
  agencyId: number,
  clientId: number,
): Promise<LatestHealthRow | null> {
  const rows = await analytics.query<LatestHealthRow>`
    SELECT agencyId, clientId, score, tier, evaluatedAt
    FROM client_health_snapshots
    WHERE agencyId = ${agencyId}
      AND clientId = ${clientId}
    ORDER BY evaluatedAt DESC
    LIMIT 1
  `;
  return rows[0] ?? null;
}
```

---

### SELECT — conditional aggregation (preferred over CASE WHEN)

```ts
interface SentimentSummaryRow {
  week: string;
  positive: number;
  neutral: number;
  negative: number;
  atRisk: number;
}

async function getWeeklySentiment(
  analytics: AnalyticsDbPort,
  agencyId: number,
  clientId: number,
  from: string,
  to: string,
): Promise<SentimentSummaryRow[]> {
  return analytics.query<SentimentSummaryRow>`
    SELECT
      toString(toStartOfWeek(messageTs)) AS week,
      countIf(sentiment = 'positive')    AS positive,
      countIf(sentiment = 'neutral')     AS neutral,
      countIf(sentiment = 'negative')    AS negative,
      countIf(isAtRisk = 1)              AS atRisk
    FROM slack_messages
    PREWHERE toYYYYMM(messageTs) BETWEEN toYYYYMM(toDate(${from})) AND toYYYYMM(toDate(${to}))
    WHERE agencyId  = ${agencyId}
      AND clientId  = ${clientId}
      AND messageTs >= ${from}
      AND messageTs <  ${to}
    GROUP BY week
    ORDER BY week ASC
  `;
}
```

Use `countIf`, `sumIf`, `avgIf` — always preferred over `COUNT(IF(...))`.

---

### INSERT — single row

```ts
async function insertMetricSnapshot(
  analytics: AnalyticsDbPort,
  row: MetricSnapshotInsert,
): Promise<void> {
  await analytics.insert('metric_snapshots', [row]);
}
```

The `insert` method on `AnalyticsDbPort` delegates to Waddler's bulk insert under the hood. Even "single row" inserts go through the `insert` path — never construct a `INSERT INTO` SQL string manually.

---

### INSERT — batch (dual-write cron pattern)

```ts
async function bulkInsertMetricSnapshots(
  analytics: AnalyticsDbPort,
  rows: MetricSnapshotInsert[],
): Promise<void> {
  if (rows.length === 0) return;
  // Port's insert method handles batching internally
  await analytics.insert('metric_snapshots', rows);
}
```

For large batches (> 10 000 rows), split into chunks of 5 000 at the call site:

```ts
const CHUNK = 5_000;
for (let i = 0; i < rows.length; i += CHUNK) {
  await analytics.insert('metric_snapshots', rows.slice(i, i + CHUNK));
}
```

---

### Dual-write pattern (cron service layer)

```ts
async function saveMetricSnapshot(
  ctx: AppContext,
  row: MetricSnapshotInsert,
): Promise<void> {
  // Primary write to MySQL — synchronous, source of truth during dual-write phase
  await ctx.db.insert(metricSnapshotsTable).values(row);

  // Shadow write to ClickHouse — fire-and-forget, never blocks the primary path
  ctx.analytics.insert('metric_snapshots', [row]).catch(err =>
    ctx.logger.warn({ err, table: 'metric_snapshots' }, 'ClickHouse shadow write failed')
  );
}
```

Rules:
- MySQL write is synchronous and throws on error — it is source of truth
- ClickHouse write is fire-and-forget (`.catch` — never `await`)
- Failed ClickHouse writes are logged at `WARN`, not `ERROR` (parity check catches drift)
- Never swallow errors silently — always log with table name and err

---

### Error handling

```ts
try {
  const rows = await analytics.query<MetricSnapshotRow>`
    SELECT agencyId, clientId, metricKey, metricValue, periodStart
    FROM metric_snapshots
    WHERE agencyId = ${agencyId}
      AND clientId = ${clientId}
    LIMIT 100
  `;
  return rows;
} catch (err) {
  ctx.logger.error({ err, agencyId, clientId }, 'ClickHouse query failed: metric_snapshots');
  // Propagate: the tRPC procedure's error boundary will return 500 to the client
  throw err;
}
```

For reader-flipped tRPC procedures, errors propagate. For dual-write crons, ClickHouse errors are caught and logged (never propagate).

---

## Query safety checklist

Before shipping any ClickHouse query in application code:

| Check | How to verify |
|-------|--------------|
| `agencyId` in WHERE | Confirm `AND agencyId = ${agencyId}` present |
| `clientId` in WHERE | Confirm `AND clientId = ${clientId}` present |
| Partition pruning via PREWHERE | Confirm `PREWHERE toYYYYMM(dateCol) BETWEEN ...` present on time-range queries |
| No `SELECT *` | Confirm all returned columns are explicitly named |
| `LIMIT` present on exploratory queries | Confirm LIMIT unless the query is a known-small result set |
| No string interpolation inside SQL string | Confirm values come from `${}` in tag position, not from string concatenation |
| Row interface defined | Confirm a typed interface exists for the generic parameter |
| Tenant isolation tested | Confirm `analytics-isolation.test.ts` covers this table |

---

## Adapter interface reference

The `AnalyticsDbPort` in `src/server/modules/_core/analytics.port.ts`:

```ts
export interface AnalyticsDbPort {
  query<T>(template: TemplateStringsArray, ...values: unknown[]): Promise<T[]>;
  insert(table: string, rows: Record<string, unknown>[]): Promise<void>;
}
```

Implementations:
- `ClickHouseAnalyticsAdapter` — production; wraps Waddler `ch` client
- `NoopAnalyticsAdapter` — dev/test; `query()` throws a readable error, `insert()` is a no-op

For test files, inject a typed mock:

```ts
const mockAnalytics: AnalyticsDbPort = {
  query: vi.fn().mockResolvedValue([]),
  insert: vi.fn().mockResolvedValue(undefined),
};
```
