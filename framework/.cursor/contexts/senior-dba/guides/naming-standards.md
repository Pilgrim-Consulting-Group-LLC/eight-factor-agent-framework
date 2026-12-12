# Entity and Attribute Naming Standards

> **Scope:** MySQL (Drizzle ORM) + ClickHouse (Waddler)
> **Status:** canonical — authoritatively derived from `src/drizzle/schema.ts` (80+ existing tables) and the ClickHouse DDL in `docs/features/refactor-04-persistence-layer/implementation-plan.md`.
> **Last updated:** 2026-04-25
> **Owner:** DBA

This document is the single source of truth for naming decisions in the 8figure data layer. When naming a new table, column, FK, index, enum, or TypeScript type — check this guide first.

---

## 1. MySQL / Drizzle naming

### 1.1 Table names

| Rule | Convention | Examples |
|------|-----------|---------|
| Casing | `camelCase` | `agencyUsers`, `clientIntegrations`, `notificationLog` |
| Plurality | Plural | `campaigns` ✅ not `campaign`; `slackMessages` ✅ not `slackMessage` |
| Drizzle variable | Same as table name, declared as `const tableName = mysqlTable('tableName', ...)` | `const agencyUsers = mysqlTable('agencyUsers', ...)` |
| No abbreviations | Spell the domain concept out | `campaignItems` ✅ not `campItems`; `integrationSyncCache` ✅ not `intSyncCache` |
| No underscores in MySQL table names | Pure camelCase — underscores are reserved for ClickHouse | `clientHealthSnapshots` ✅ not `client_health_snapshots` |

### 1.2 Column names

| Rule | Convention | Examples |
|------|-----------|---------|
| Casing | `camelCase` | `agencyId`, `createdAt`, `tokenHash` |
| Primary key | Always `id` (auto-increment `serial` or `int().autoincrement()`) | `id` |
| Tenant FK (agency level) | `agencyId` (Int/int) | `agencyId` |
| Tenant FK (client level) | `clientId` (Int/int) | `clientId` |
| FK to another table | `{entitySingular}Id` | `userId`, `clientId`, `reportId` |
| Boolean columns | Descriptive verb or adjective — no `is` prefix required but common | `isRead`, `isActive`, `isAtRisk`, `enabled` |
| Timestamp: creation | `createdAt` | `createdAt` |
| Timestamp: update | `updatedAt` | `updatedAt` |
| Timestamp: event-specific | `{event}At` | `acknowledgedAt`, `deliveredAt`, `openedAt` |
| Date-only columns | `{descriptor}` or `{event}Date` / `{period}` | `weekOf`, `periodStart`, `periodEnd`, `meetingDate` |
| JSON blob columns | `{descriptor}` or `{noun}Json` | `signals`, `dataJson`, `assignedClientIds` |
| Enum columns | `camelCase`, typed via Drizzle `.enum(['a','b','c'])` | `status`, `role`, `senderType` |
| Computed / cached text | `{noun}Generated`, `{noun}Final`, `{noun}Text` | `narrativeGenerated`, `transcriptText` |

### 1.3 Index names

| Rule | Convention | Examples |
|------|-----------|---------|
| Pattern | `idx_{tableName}_{columnOrColumns}` (snake_case for the index name only) | `idx_metric_snapshots_client_platform_key_period` |
| Unique index | `{tableName}_{columns}_uniq` | `agency_signal_overrides_agency_signal_uniq` |
| Composite: join with `_` | List columns in query order | `idx_notifications_client_user` |

### 1.4 Enums

| Rule | Convention | Examples |
|------|-----------|---------|
| Drizzle inline enum | Use `.enum([...])` on the column directly | `status: varchar('status', { enum: ['draft','active','complete'] })` |
| Values | `snake_case` or `camelCase` string literals matching existing domain vocabulary | `'ready_for_review'`, `'approved'`, `'8fa_admin'` |
| No separate mysqlEnum | Prefer inline enums; only extract to a `mysqlEnum` constant if the same set is shared across ≥ 3 columns | Rare in this codebase |

### 1.5 TypeScript types (Drizzle-inferred)

| Rule | Convention | Examples |
|------|-----------|---------|
| Insert type | `type New{EntitySingularPascal} = typeof {tableName}.$inferInsert` | `type NewMetricSnapshot = typeof metricSnapshots.$inferInsert` |
| Select type | `type {EntitySingularPascal} = typeof {tableName}.$inferSelect` | `type MetricSnapshot = typeof metricSnapshots.$inferSelect` |
| Re-export location | Defined alongside the table in the sub-domain schema file; re-exported through `schema/index.ts` barrel | `src/drizzle/schema/watchdog.ts` |

---

## 2. ClickHouse naming

ClickHouse and MySQL use **different conventions** intentionally — the difference (snake_case tables vs camelCase tables) makes it immediately obvious which database a table lives in.

### 2.1 Table names

| Rule | Convention | Examples |
|------|-----------|---------|
| Casing | `snake_case` | `metric_snapshots`, `keyword_ranking_history`, `slack_messages` |
| Plurality | Plural | `metric_snapshots` ✅ not `metric_snapshot` |
| No camelCase | Underscores separate words | `client_health_snapshots` ✅ not `clientHealthSnapshots` |
| Mirror the MySQL table name (snake_cased) | Map from camelCase MySQL to snake_case ClickHouse | MySQL: `metricSnapshots` → ClickHouse: `metric_snapshots` |
| No `ch_` or `f8_` prefix | The database name (`F8` / `8figure`) provides the namespace | `metric_snapshots` ✅ not `ch_metric_snapshots` |

### 2.2 Column names

| Rule | Convention | Examples |
|------|-----------|---------|
| Casing | `camelCase` | `agencyId`, `clientId`, `metricKey`, `periodStart` |
| Match MySQL column names exactly | When a column exists in both databases, use the identical name | MySQL `clientId` → ClickHouse `clientId` |
| Tenant columns (required in every table) | `agencyId Int32` and `clientId Int32 NOT NULL` | See DDL in implementation-plan.md §1.3 |
| Partition key column | The primary date/datetime column used in `PARTITION BY` — use the same name as MySQL | `periodStart`, `recordedAt`, `messageTs`, `evaluatedAt` |
| `LowCardinality` columns | String columns with < 10 000 distinct values (platform names, enum-like values) | `platform LowCardinality(String)`, `metricKey LowCardinality(String)` |
| Nullable | `Nullable(T)` — only for columns that are genuinely optional | `dimensionValue Nullable(String)`, `userId Nullable(String)` |

### 2.3 Type selection guide

| MySQL type | ClickHouse type | Notes |
|-----------|----------------|-------|
| `int` / `serial` | `Int32` | `Int64` if values can exceed 2^31 |
| `bigint` | `Int64` | |
| `varchar(n)` low-cardinality | `LowCardinality(String)` | Platform names, metric keys, status enums |
| `varchar(n)` high-cardinality / free text | `String` | Slack message text, URLs, free-form content |
| `text` / `longtext` | `String` | |
| `decimal(20,4)` | `Decimal(20, 4)` | Comes back as string in TypeScript — cast explicitly |
| `tinyint(1)` (boolean) | `UInt8` with `DEFAULT 0` | `isAtRisk UInt8 DEFAULT 0` |
| `date` | `Date` | Comes back as `'YYYY-MM-DD'` string |
| `datetime` / `timestamp` | `DateTime` | Comes back as `'YYYY-MM-DD HH:MM:SS'` string |
| `json` | `String` (JSON stored as string) | Parse in application layer |
| `enum(...)` | `LowCardinality(String)` | Enum validation is the application's responsibility |

### 2.4 ORDER BY convention

Every ClickHouse table's `ORDER BY` follows this pattern:

```sql
ORDER BY (clientId, <primary_date_column>)
-- or, if agencyId is useful for range scans across all clients of an agency:
ORDER BY (agencyId, clientId, <primary_date_column>)
```

Rules:
- Tenant key(s) come **first** — this makes point-client queries use the sparse index
- The primary time column comes **last** — this enables efficient range scans within a client
- Do not include high-cardinality free-text columns in ORDER BY

### 2.5 PARTITION BY convention

```sql
PARTITION BY toYYYYMM(<primary_date_column>)
```

- Always partition by month
- Always use the same column that appears last in ORDER BY
- Never partition by a non-date column

### 2.6 TypeScript row interfaces (Waddler)

| Rule | Convention | Examples |
|------|-----------|---------|
| Naming | `{EntitySingularPascal}Row` | `MetricSnapshotRow`, `SlackMessageRow`, `KeywordRankingRow` |
| Location | Defined in the module that owns the ClickHouse repository (e.g. `src/server/modules/metrics/metric-snapshot.analytics.ts`) | |
| Nullable columns | `field: string \| null` or `field: number \| null` | `userId: string \| null` |
| Date/DateTime columns | Type as `string` — ClickHouse returns these as strings | `periodStart: string` |
| Decimal columns | Type as `string` — ClickHouse returns Decimal as string | `metricValue: string` |
| Insert interface | `{EntitySingularPascal}Insert` | `MetricSnapshotInsert` — matches the shape expected by `analytics.insert()` |

---

## 3. Cross-cutting rules

| Rule | Applies to | Description |
|------|-----------|-------------|
| Tenant boundary — both keys required | MySQL + ClickHouse | Every table that stores per-client data MUST have both `agencyId` AND `clientId`. A table with `clientId` alone is permitted only if `clientId` globally unique (it is not — clientId is agency-scoped). |
| `createdAt` on every table | MySQL + ClickHouse | Every table has a `createdAt` column with a server default (`DEFAULT now()` or `DEFAULT CURRENT_TIMESTAMP`). ClickHouse also gets `createdAt DateTime DEFAULT now()`. |
| No abbreviations | MySQL + ClickHouse | `agencyId` not `agId`; `clientId` not `cid`; `metricValue` not `val` |
| No generic names | MySQL + ClickHouse | `value`, `data`, `info`, `extra` are banned as standalone column names. Use `metricValue`, `signalData`, `profileInfo`. |
| Stable names — no renames without migration | MySQL (Drizzle) | Column renames require a Drizzle migration (`drizzle-kit generate` + `migrate`). ClickHouse column renames require `ALTER TABLE ... RENAME COLUMN` DDL plus application code update. |

---

## 4. Quick reference cheat sheet

```
MySQL tables:      camelCase plural           agencyUsers, metricSnapshots
MySQL columns:     camelCase                  agencyId, createdAt, isRead
MySQL indexes:     snake_case idx_            idx_metric_snapshots_client_platform_key_period
MySQL types (TS):  typeof table.$inferSelect  MetricSnapshot, NewMetricSnapshot

ClickHouse tables: snake_case plural          metric_snapshots, slack_messages
ClickHouse cols:   camelCase (match MySQL)    agencyId, clientId, periodStart, metricKey
ClickHouse types:  LowCardinality(String)     for enums/platforms
                   String                     for free text
                   Date / DateTime            for dates (returned as string in TS)
                   Decimal(20,4)              for money/metrics (returned as string in TS)
                   UInt8                      for booleans
TS row interfaces: {Singular}Row              MetricSnapshotRow, SlackMessageRow
TS insert types:   {Singular}Insert           MetricSnapshotInsert
```
