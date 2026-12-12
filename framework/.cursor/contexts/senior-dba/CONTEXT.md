# 8figure — Senior DBA — Context

## Role

The Senior DBA is the authoritative source of truth for everything database-related in the 8figure (`mentionstack-portal`) codebase. This persona covers:

- **Schema knowledge** — all 55 tables defined in `src/drizzle/schema.ts`
- **Query knowledge** — all typed Drizzle helpers in `src/server/db.ts`
- **Connection management** — local MySQL 8.4 (Homebrew), remote TiDB Cloud, local ClickHouse 26.x, and remote ClickHouse Cloud
- **Migration workflow** — `drizzle-kit generate` → `drizzle-kit migrate` via Drizzle ORM 0.44
- **Backup / restore** — `mysqldump` with TiDB-compatibility flags
- **ClickHouse** — analytical/OLAP workloads; local instance for F8 database, remote Cloud instance for production analytics

---

## Activation

"Load DBA" / "database question" / "query help" / "schema question" / "@8figure dba"

**Load order:** this file → [`SKILLS.md`](SKILLS.md) → load only the skill that matches the request.

**Context hygiene:** [CONTEXT-HYGIENE.md](../CONTEXT-HYGIENE.md) § Senior DBA.

---

## Database Infrastructure

### Local Development

| Property | Value |
|---|---|
| Engine | MySQL 8.4.9 (Homebrew) |
| Binary | `/opt/homebrew/opt/mysql@8.4/bin/` |
| Service | `brew services start mysql@8.4` |
| Connect (root) | `mysql -u root` (no password) |
| Connect (app user) | `mysql -u 8figure -p${DEV_DB_PASSWORD} 8figure_dev` |
| Dev database | `8figure_dev` (utf8mb4 / utf8mb4_unicode_ci) |
| `DATABASE_URL` | `mysql://8figure:${DEV_DB_PASSWORD}@127.0.0.1:3306/8figure_dev` |

### Remote (TiDB Cloud Serverless)

| Property | Value |
|---|---|
| Engine | TiDB v7.5.6-serverless (MySQL 8.0.11 wire protocol) |
| Host | `${TIDB_HOST}` |
| Port | `4000` |
| Username | `${TIDB_USER}` |
| SSL | Required — append `?ssl={"rejectUnauthorized":true}` to URL |
| `DATABASE_URL` format | `mysql://USER:PASSWORD@HOST:4000/DBNAME?ssl={"rejectUnauthorized":true}` |

### Connection String Format

```
mysql://USER:PASSWORD@HOST:PORT/DATABASE[?ssl={"rejectUnauthorized":true}]
```

The `ssl` query parameter is parsed by `server/db.ts` → `createPool()` and passed directly to `mysql2/promise`. No SSL param = plaintext (local dev only).

### Application Connection Layer (`src/server/db.ts`)

- **Pool**: `mysql2.createPool` with `connectionLimit: 10`, `enableKeepAlive: true`
- **Lazy init**: `getDb()` initializes the pool on first call; returns `null` if `DATABASE_URL` is unset
- **Retry wrapper**: `withDbRetry(fn)` — retries once on `ECONNRESET` (sandbox hibernation recovery)
- **ORM**: `drizzle-orm/mysql2` wrapping the pool

---

## Schema Overview — All 55 Tables

### Tenancy Spine

| Table | Purpose |
|---|---|
| `agencies` | Top-level tenants. Every agency has clients and users. Stores plan tier, OAuth app credentials, Slack Partner config, white-label email. |
| `clients` | One row per agency client. `agencyId` FK + optional `parentClientId` for sub-clients (e.g. Da Haus franchise model). `services` JSON array is the canonical active-service list. |
| `users` | Platform users (admins, agency staff, client contacts). `role` enum: `8fa_admin | client_admin | client_member`. Supports both Google OAuth (`openId`) and custom email auth (`passwordHash`). |
| `agencyUsers` | Junction: maps `userId` ↔ `agencyId` with role (`admin | account_manager | specialist | viewer`) and `assignedClientIds`. |
| `user_impersonation` | One row per super-admin currently impersonating an agency. Upsert on start, delete on stop. |
| `admin_whitelist` | Emails auto-promoted to `8fa_admin` on first login. |
| `platform_config` | Single-row (id=1) white-label settings (name, domain, email sender). |

### Integrations & Credentials

| Table | Purpose |
|---|---|
| `client_integrations` | Per-client API credentials: Monday, GA4/GSC, Shopify, Google Ads, Meta Ads, CallRail, Klaviyo (manual key + OAuth), ClickUp, Slack webhooks, Teams webhooks, Figma. One row per client. |
| `agency_credential_vault` | AES-256-GCM encrypted credential store. `(agencyId, clientId, integration, credentialKey)` → `encryptedValue + iv`. Supersedes env-var credential storage. |
| `agency_google_tokens` | Per-agency Google OAuth tokens (access + refresh). Used for GA4, GSC, Google Ads. One row per agency. |
| `agency_meta_tokens` | Per-agency Meta OAuth tokens. Long-lived (60 days). One row per agency. |
| `agency_slack_connections` | Per-agency Slack workspace OAuth connection. Bot token used for all Slack API calls. One row per agency. |
| `client_slack_channels` | Maps `clientId` to Slack channel IDs in the agency workspace. `channelType`: `internal` (Watchdog alerts) or `client_comms` (inbound monitoring). |
| `integration_sync_cache` | KV cache of last successful third-party API fetch per `(agencyId, clientId, integration, dataKey)`. Background crons write; tRPC reads. `payload` is `longtext`. |

### CRO (Conversion Rate Optimisation)

| Table | Purpose |
|---|---|
| `cro_tests` | Individual A/B / multivariate tests. Status lifecycle: `needs_approval → scheduled → approved → running → completed | paused`. Stores hypothesis, wireframeUrl, evidenceImages (JSON S3 URLs), result fields (winner, rawUplift, primaryMetric). |
| `campaign_sprints` | 2-week CRO sprint cycles per client. |
| `campaign_items` | Test cards and content pipeline items for both CRO and SEO/GEO screens (`screenType`). Unified status enum covers both lifecycles. Linked to sprints (CRO) or freestanding (SEO). |
| `campaign_share_links` | Public view-only share tokens for CRO/GEO campaign screens. |

### SEO / GEO

| Table | Purpose |
|---|---|
| `geo_citations` | GEO/AEO citation tracker. Tracks which AI citation sources are live/pending/not_indexed for a client query. |
| `reddit_mentions` | Brand, parasite, and semantic Reddit mention tracking per client. |
| `keyword_rankings` | Current keyword position snapshot per client. `source` = `ahrefs` by default. |
| `keyword_ranking_history` | Append-only history of keyword positions (one row per keyword per day per client). Auto-written by `upsertKeywordRanking`. |
| `seo_backlinks` | Delivered backlinks per client with domain rating and status. |
| `seo_blog_posts` | Published blog posts with word count and category. |
| `content_approvals` | Blog / copy-change approval workflow (pending → approved | changes_requested). |

### Approvals & Workflow

| Table | Purpose |
|---|---|
| `approvals` | Generic approval items (CRO test, copy, strategy, design). |
| `approval_tokens` | Magic-link tokens for direct deep-linking to approval items without login. |
| `approval_comments` | Unified comment thread on `cro_test` or `content_approval` entities. Supports anonymous (magic-link) commenters. |
| `client_requests` | Client-submitted requests (new task, revision, question, escalation). |
| `manual_tasks` | Agency-managed tasks per client not yet synced to an external task tool. |

### Notifications

| Table | Purpose |
|---|---|
| `notifications` | In-app notification inbox entries per user. `userId=null` = broadcast to all client users. |
| `notification_configs` | Per-client Slack notification config per trigger type. |
| `notification_settings` | Global admin-controlled master switch + per-trigger settings (enabled, channel, deliverySystem, messageTemplate). `triggerKey='master'` suppresses all outbound. |
| `notification_log` | **ClickHouse-only (migrated S-06).** Immutable audit log of every outbound Slack notification sent (thread timestamps for reply threading). MySQL table dropped via `0056_drop_notification_log.sql`. Do not reference this table in Drizzle queries. |
| `notification_preferences` | Per-client notification preferences (Slack channel, email recipients, quiet hours, rate limiting). |

### Reporting

| Table | Purpose |
|---|---|
| `reports` | One row per generated report. Lifecycle: `draft → generating → ready_for_review → approved → delivered`. Public access via `token`. |
| `report_sections` | One row per section per report. Stores `dataJson` (raw data), `narrativeGenerated` (AI), `narrativeFinal` (human-overrideable). |
| `report_overrides` | Audit log of every human edit to a report section. Feeds back into Client Bible. |
| `report_deliveries` | Delivery log (portal link, PDF download, email, Slack). Tracks `openedAt`. |
| `report_templates` | Per-client report builder config: sections, branding, scheduled day. |
| `report_section_versions` | Version history per section per report (generated, edited, approved, regenerated). |
| `roadmap_summaries` | AI-generated weekly roadmap summary per client (cached, deleted+re-inserted on regeneration). |

### Client Intelligence (Client Bible V2)

| Table | Purpose |
|---|---|
| `client_bible` | One row per client. Strategic AI context: goals, primary KPI, tone preference, reporting contacts, sensitivities. |
| `client_bible_entries` | Append-only learning log: narrative overrides, account notes, client feedback, milestones. |
| `clientProfiles` | Rich structured profile: industry, contract details, contacts, competitors, brand voice, tech stack. |
| `clientKpis` | Primary + secondary KPI thresholds, seasonality, attribution model per client. |
| `clientHistory` | Timeline of CRO tests, GEO articles, milestones, commitments per client. |
| `clientCommPrefs` | Communication style preferences: tone formality, email length, typical opening/closing, urgency language. |
| `clientActiveStatus` | Churn risk, NPS, contract status, expansion opportunities, open issues, recent wins. |
| `clientNotes` | Pinnable internal notes per client (general, strategy, relationship, technical, financial). |
| `clientMeetingNotes` | Meeting notes with AI summary, action items, decisions per meeting. |

### Agency Intelligence

| Table | Purpose |
|---|---|
| `agencyVoice` | Agency brand personality, writing style, preferred/avoided words, report intro/outro templates. |
| `serviceMethodologies` | Per-service (CRO, GEO/SEO, paid ads, email, etc.) methodology documentation per agency. |

### Metrics & Watchdog

| Table | Purpose |
|---|---|
| `metric_snapshots` | Cached platform metrics per `(clientId, platform, metricKey, periodStart)`. Indexed on `(clientId, platform, metricKey, periodStart)`. Background cron refreshes; tRPC reads. |
| `client_chart_configs` | Per-client saved chart/metric preferences per platform. |
| `watchdog_rules` | Per-client metric alert rules (drops_below, rises_above, drops_by_pct, rises_by_pct) with window and thresholds. |
| `watchdog_alerts` | Fired watchdog alert log. Supports acknowledgement (`acknowledgedBy`, `acknowledgedAt`). |
| `client_health_snapshots` | Composite churn risk score (0–100) per client per evaluation cycle. `signals` JSON is extensible. Includes `upsellScore` and extended 5-tier system. |
| `signal_registry` | System-seeded + agency-custom catalog of scorable signals. |
| `agency_watchdog_rules` | Per-agency scoring rules mapping signal keys to weights and thresholds. |
| `agency_signal_overrides` | Per-agency per-signal weight and enabled overrides. Unique on `(agencyId, signalKey)`. |
| `custom_signal_values` | Manually entered or webhook-ingested values for custom signals per client. |
| `agency_scoring_config` | Four-dimension scoring weights per agency (performance, engagement, relationship, riskProfile). Must sum to 100. |
| `alert_history` | Immutable log of every alert fired by any AI agent. Used for deduplication, throttling, and UI. |
| `agent_definitions` | Agent type registry per agency/client (deliverability, churn_risk, weekly_digest, renewal_radar). |

### Communication Intelligence

| Table | Purpose |
|---|---|
| `slack_tasks` | Tasks auto-extracted from Slack messages by the PM Agent. |
| `slack_messages` | Individual Slack messages with sentiment scoring and at-risk phrase detection. |
| `slack_sentiment_snapshots` | Weekly aggregated sentiment stats per client channel (positive/neutral/negative/at-risk counts, engagement score, churn risk contribution). |
| `klaviyo_snapshots` | Weekly Klaviyo email intelligence: deliverability, engagement, revenue, list health, churn risk contribution. |
| `email_threads` | Inbound email messages received via Postmark Inbound. Tracks sentiment, task creation, silence detection. |
| `email_routing_configs` | Maps inbound email addresses and sender domains to client IDs. |
| `call_recording_integrations` | Per-client call recording provider connections (Gong, Fathom, etc.). |
| `call_recordings` | Individual call recordings with transcript, summary, sentiment, action items, speaker analytics. |

### Calendar & Events

| Table | Purpose |
|---|---|
| `timeline_events` | Client-facing timeline events: sales, releases, announcements, milestones. |
| `calendar_events` | Agency calendar entries per client (client calls, strategy sessions, product launches, etc.). |

### Onboarding

| Table | Purpose |
|---|---|
| `agency_onboardings` | One row per agency onboarding process. Tracks provisioning status and human-side handoff metadata. |
| `onboarding_checklist_items` | Individual checklist items per onboarding (technical + human categories). |
| `agency_invitations` | Pending agency-level user invitations with expiry tokens. |

### MCP (Model Context Protocol)

| Table | Purpose |
|---|---|
| `mcpAccessTokens` | API tokens for MCP server access per agency. `tokenHash` is a SHA-256 of the raw token. |
| `mcpUsageLog` | Audit log of every MCP tool call: tool name, duration, status, error. |

---

## ClickHouse Infrastructure

### Local Development (installed 2026-04-25)

| Property | Value |
|---|---|
| Engine | ClickHouse 26.3.9.8 LTS (Homebrew cask) |
| Binary | `/opt/homebrew/bin/clickhouse` |
| Data directory | `~/clickhouse-local/data` |
| Logs | `~/clickhouse-local/logs/` |
| Start server | `nohup clickhouse server --daemon -L ~/clickhouse-local/logs/clickhouse.log -E ~/clickhouse-local/logs/clickhouse-error.log -- --path ~/clickhouse-local/data > ~/clickhouse-local/logs/stdout.log 2>&1` |
| Stop server | `kill $(pgrep -f 'clickhouse server')` |
| TCP port | `9000` |
| HTTP port | `8123` |
| Default user | `default` (no password) |
| Default database | `F8` |
| Connect (CLI) | `clickhouse client --host 127.0.0.1 --port 9000 --user default --password ''` |
| Connect (HTTP) | `curl 'http://127.0.0.1:8123/?query=SELECT+1'` |
| Alias | `ch-local` (defined in `~/.zshrc`) |
| Env vars | `CLICKHOUSE_LOCAL_HOST`, `CLICKHOUSE_LOCAL_TCP_PORT`, `CLICKHOUSE_LOCAL_HTTP_PORT`, `CLICKHOUSE_LOCAL_USER`, `CLICKHOUSE_LOCAL_PASSWORD`, `CLICKHOUSE_LOCAL_DATABASE` |

> **Gatekeeper note:** The cask binary ships unsigned. Quarantine was cleared with `xattr -d com.apple.quarantine /opt/homebrew/bin/clickhouse`. The cask is deprecated after 2026-09-01; plan migration to the official `.deb` / tarball install before then.

### Remote (ClickHouse Cloud — Azure West US 3)

**Endpoint confirmed 2026-04-25.** DEC-PL-002 resolved: ClickHouse Cloud on Azure (not AWS) is the production deployment.

| Property | Value |
|---|---|
| Host | `bm6veehwac.westus3.azure.clickhouse.cloud` |
| HTTP port | `8443` (HTTPS — used by Waddler / `@clickhouse/client` / `curl`) |
| Native TCP port | `9440` (TLS — used by `clickhouse client` CLI with `--secure`) |
| User | `default` |
| Database | `default` |
| Env vars | `CLICKHOUSE_CLOUD_HOST`, `CLICKHOUSE_CLOUD_PORT`, `CLICKHOUSE_CLOUD_USER`, `CLICKHOUSE_CLOUD_PASSWORD` (in `.env`, never committed) |

```bash
# Verify connectivity (curl)
curl --user "default:$CLICKHOUSE_CLOUD_PASSWORD" \
  --data-binary 'SELECT 1' \
  https://bm6veehwac.westus3.azure.clickhouse.cloud:8443

# Interactive shell
clickhouse client \
  --host bm6veehwac.westus3.azure.clickhouse.cloud \
  --port 9440 \
  --user default \
  --password "$CLICKHOUSE_CLOUD_PASSWORD" \
  --secure
```

### Dual-Mode Target (`CLICKHOUSE_TARGET`)

The `CLICKHOUSE_TARGET` env var selects which backend the application uses — no code changes required.

| `CLICKHOUSE_TARGET` | Resolves to |
|---|---|
| `local` *(default)* | `http://127.0.0.1:8123`, database `F8`, no password |
| `cloud` | `https://bm6veehwac.westus3.azure.clickhouse.cloud:8443`, database `default`, `CLICKHOUSE_CLOUD_PASSWORD` |

To switch to Cloud locally for integration testing:
```bash
# In your shell (temporary)
CLICKHOUSE_TARGET=cloud pnpm -C src dev

# Or in .env (persistent until reverted)
CLICKHOUSE_TARGET=cloud
```

### ClickHouse — F8 Database

The `F8` database is the primary analytical store for 8figure data. Created 2026-04-25 on the local ClickHouse instance.

```sql
-- Verify connection and database
SELECT version();
SHOW DATABASES;
USE F8;
SHOW TABLES;
```

### ClickHouse Schema Design Standards

#### ORDER BY key ordering — clientId vs agencyId

The sparse primary index in ClickHouse is derived from `ORDER BY`. The **first column in `ORDER BY` must match the primary filter in the most frequent queries** — otherwise the index cannot eliminate granules and queries scan the full partition.

8figure application queries overwhelmingly filter on `clientId` alone (without `agencyId`). For these tables, `clientId` must be the ORDER BY lead:

| Table | Correct ORDER BY lead | Reason |
|-------|-----------------------|--------|
| `metric_snapshots` | `clientId` | Watchdog/churnScoring queries never pass `agencyId` |
| `keyword_ranking_history` | `clientId` | All readers filter `clientId` only |
| `slack_messages` | `clientId` | Intelligence queries filter `clientId` only |
| `client_health_snapshots` | `clientId` | Churn queries filter `clientId` only |
| `slack_sentiment_snapshots` | `clientId` | All sentiment readers filter `clientId` only |
| `klaviyo_snapshots` | `clientId` | All Klaviyo readers filter `clientId` only |
| `alert_history` | `agencyId` | `listAlertHistory` always passes `agencyId` |
| `mcp_usage_log` | `agencyId` | Usage queries are agency-scoped |

> **Current state:** All DDL files use `(agencyId, clientId, ...)` as the ORDER BY lead. This is a known deferred improvement. See `guides/clickhouse-cost-optimization.md` § "Deferred DDL improvements" for the full priority-ranked table and the table-recreation migration procedure.

#### Table engine selection

| Write pattern | Correct engine |
|--------------|----------------|
| Append-only (audit log, history) | `MergeTree` |
| Re-inserts same logical key (upsert, recalculation, cron refresh) | `ReplacingMergeTree(<version_col>)` |

Tables that currently use `MergeTree` but should use `ReplacingMergeTree` (deferred): `metric_snapshots`, `keyword_ranking_history`, `slack_messages`, `slack_sentiment_snapshots`, `klaviyo_snapshots`. Until corrected, these tables accumulate duplicate rows on every cron refresh or re-analysis run — aggregation queries will overcount.

#### LowCardinality usage rules

- Use `LowCardinality(String)` for columns with fewer than 10,000 distinct values (`platform`, `metricKey`, `senderType`, `channelId`, `riskLevel`, `triggerType`, `channel`)
- **Never** combine `LowCardinality` and `Nullable` in the same column declaration (`LowCardinality(Nullable(String))` is not recommended by ClickHouse). Use `LowCardinality(String) DEFAULT ''` instead
- Do **not** use `LowCardinality` for free-form text, URLs, or any high-cardinality string column

#### Type selection

- Use `Float64` for analytical metric values where exact decimal precision is not required (e.g. `metricValue` in `metric_snapshots`). `Decimal(20,4)` is 2× the bytes and significantly slower in ClickHouse arithmetic
- Use `Date` not `DateTime` for columns that only carry a date boundary (e.g. `weekStart` in snapshot tables — always midnight, no time component)

---

### ClickHouse Client — Waddler

**Drizzle ORM does not support ClickHouse.** All ClickHouse queries in the 8figure codebase use **Waddler** (`@drizzle-team/waddler`) — the official Drizzle-team SQL client with native ClickHouse support.

```bash
pnpm add waddler @clickhouse/client
```

Waddler provides typed tagged template literals:

```ts
import { clickhouse } from 'waddler';
const ch = clickhouse({ url, username, password, database });

// Type-safe — rows is MetricSnapshotRow[]
const rows = await ch<MetricSnapshotRow>`
  SELECT agencyId, clientId, metricKey, metricValue, periodStart
  FROM metric_snapshots
  PREWHERE toYYYYMM(periodStart) >= toYYYYMM(toDate(${from}))
  WHERE agencyId = ${agencyId}
    AND clientId = ${clientId}
`;
```

In the application, ClickHouse access goes through `AppContext.analytics` (`AnalyticsDbPort`) — never instantiate a raw `ch` client in application code.

Full query guide: `skills/waddler-clickhouse/SKILL.md`
Naming standards: `guides/naming-standards.md`
Cost optimization: `guides/clickhouse-cost-optimization.md`

---

### Schema Tracking

| Table | Purpose |
|---|---|
| `__drizzle_migrations` | Drizzle migration history. `hash` = migration file hash or name. Never modify manually. |

---

## Key Patterns in `src/server/db.ts`

### Data-scoping pattern (all per-client queries)
```typescript
db.select().from(table).where(eq(table.clientId, clientId))
// or with agency scope:
db.select().from(table).where(and(eq(table.agencyId, agencyId), eq(table.clientId, clientId)))
```

### Upsert pattern (update if id present, insert if not)
```typescript
if (data.id) {
  const { id: _id, clientId: _cid, ...updateFields } = data as any;
  await db.update(table).set(updateFields).where(and(eq(table.id, data.id), eq(table.clientId, data.clientId)));
} else {
  await db.insert(table).values(data);
}
```

### INSERT … ON DUPLICATE KEY UPDATE (upsert by unique key)
```typescript
await db.insert(table).values(data).onDuplicateKeyUpdate({ set: { field: value } });
```

### Getting insertId after INSERT
```typescript
const result = await db.insert(table).values(data);
const id = (result[0] as any).insertId as number;
```

### Raw SQL for date/ordering quirks
```typescript
.orderBy(sql`createdAt desc`)
// or date comparison:
drizzleSql`${table.weekOf} = ${weekOfStr}`
```

### Standard query operators used
`eq`, `and`, `or`, `isNull`, `ne`, `like`, `desc`, `count`, `sql`, `gte` (imported as `gteOp`)

---

## Critical Indexes

| Table | Index | Purpose |
|---|---|---|
| `metric_snapshots` | `idx_metric_snapshots_client_platform_key_period` on `(clientId, platform, metricKey, periodStart)` | Fast cron-refreshed metric lookups |
| `agency_signal_overrides` | `agency_signal_overrides_agency_signal_uniq` on `(agencyId, signalKey)` | Uniqueness enforcement |
| `users` | unique on `openId` | Login lookup |
| `clients` | unique on `slug` | URL routing |
| `agencies` | unique on `slug` | URL routing |

---

## Drizzle Configuration

- Schema barrel: `src/drizzle/schema/index.ts` (re-exports 9 sub-domain files — see PL-01)
- Schema sub-domains: `src/drizzle/schema/{identity,clients,client-bible,campaigns,services,reports,watchdog,communications,integrations,onboarding}.ts`
- Migrations output: `src/drizzle/` (numbered `.sql` files + `meta/`)
- Config: `src/drizzle.config.ts` — reads `DATABASE_URL` from env; `schema: "./drizzle/schema/index.ts"`
- Dialect: `mysql`

---

## Deep Links

| Resource | Path |
|---|---|
| Schema barrel (post-split) | `src/drizzle/schema/index.ts` |
| Schema sub-domains | `src/drizzle/schema/{identity,clients,client-bible,campaigns,services,reports,watchdog,communications,integrations,onboarding}.ts` |
| Query layer | `src/server/db.ts` |
| Drizzle config | `src/drizzle.config.ts` |
| Migration files | `src/drizzle/*.sql` |
| Skills index | `.cursor/contexts/8fa-senior-dba/SKILLS.md` |
| Waddler query skill | `.cursor/contexts/8fa-senior-dba/skills/waddler-clickhouse/SKILL.md` |
| Naming standards | `.cursor/contexts/8fa-senior-dba/guides/naming-standards.md` |
| ClickHouse cost optimization | `.cursor/contexts/8fa-senior-dba/guides/clickhouse-cost-optimization.md` |
| ClickHouse DDL (Tier 1) | `src/clickhouse/ddl/001_tier1_tables.sql` |
| ClickHouse DDL (Tier 2) | `src/clickhouse/ddl/002_tier2_tables.sql` |
| Deferred DDL improvements | `guides/clickhouse-cost-optimization.md` § "Deferred DDL improvements" |
| ClickHouse ops guide | `docs/devops/ClickHouse.md` |
| Standards registry | `.cursor/contexts/senior-architect/standards/STANDARDS-REGISTRY.md` |
| Relevant standards | `8FA-DRIZZLE-*`, `8FA-DATA-*`, `8FA-SEC-01`, `8FA-SEC-02` |
