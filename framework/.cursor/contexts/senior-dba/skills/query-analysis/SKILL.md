# Skill: query-analysis

## Purpose

Understand, explain, write, and review database queries in this codebase. All application queries use Drizzle ORM v0.44 with `drizzle-orm/mysql2`. This skill covers: reading existing query functions, writing new ones, and auditing for data-scoping safety.

## When to use

- "Write a query to fetch X for client Y"
- "How is X queried in the codebase?"
- "What does function `getMetricSnapshots` do?"
- "Is this query safe? Does it scope by clientId?"
- "How do I do a GROUP BY in Drizzle?"
- "Translate this SQL to Drizzle"

---

## Step-by-step

### Step 1 — Identify the table(s)

Use the schema-reference skill or `src/drizzle/schema.ts` to confirm column names and types.

### Step 2 — Identify the query function if it already exists

The primary query layer is `src/server/db.ts`. Check if a function exists before writing a new one.

### Step 3 — Write or explain the query

Follow the patterns below. Always include the data-scoping check.

### Step 4 — Audit for data-scoping

Every query that returns per-client data MUST include `eq(table.clientId, clientId)` in the WHERE clause. Agency-scoped queries also need `eq(table.agencyId, agencyId)`.

---

## Drizzle ORM Patterns (8figure codebase)

### Imports always needed

```typescript
import { and, count, desc, eq, isNull, like, ne, or, sql } from "drizzle-orm";
import { gte as gteOp } from "drizzle-orm";
import { getDb, withDbRetry } from "../db";
import { tableName, type TableType } from "../../drizzle/schema";
```

### Basic SELECT — all rows for a client

```typescript
export async function getItemsByClientId(clientId: number): Promise<Item[]> {
  const db = await getDb();
  if (!db) return [];
  return db
    .select()
    .from(items)
    .where(eq(items.clientId, clientId))
    .orderBy(desc(items.createdAt));
}
```

### SELECT — single row by id + clientId (prevents cross-client access)

```typescript
export async function getItemById(id: number, clientId: number): Promise<Item | undefined> {
  const db = await getDb();
  if (!db) return undefined;
  const result = await db
    .select()
    .from(items)
    .where(and(eq(items.id, id), eq(items.clientId, clientId)))
    .limit(1);
  return result[0] ?? undefined;
}
```

### SELECT — specific columns only (projection)

```typescript
const rows = await db
  .select({ id: users.id, name: users.name, email: users.email })
  .from(users)
  .where(eq(users.agencyId, agencyId))
  .orderBy(users.name);
```

### SELECT — with COUNT

```typescript
const [result] = await db
  .select({ count: count() })
  .from(notifications)
  .where(and(eq(notifications.clientId, clientId), eq(notifications.isRead, false)));
return result?.count ?? 0;
```

### SELECT — OR condition (e.g. targeted + broadcast notifications)

```typescript
.where(and(
  eq(notifications.clientId, clientId),
  or(eq(notifications.userId, userId), isNull(notifications.userId))
))
```

### SELECT — LIKE search

```typescript
const q = `%${query.trim().replace(/[%_\\]/g, "\\$&")}%`;
.where(and(
  eq(callRecordings.clientId, clientId),
  or(
    like(callRecordings.title, q),
    like(callRecordings.transcriptText, q)
  )
))
```

### SELECT — date range with GTE

```typescript
import { gte as gteOp } from "drizzle-orm";
const since = Date.now() - 30 * 24 * 60 * 60 * 1000;
.where(and(eq(callRecordings.clientId, clientId), gteOp(callRecordings.meetingDate, since)))
```

### SELECT — raw SQL comparisons (date string comparison)

```typescript
import { sql } from "drizzle-orm";
// inside a query:
drizzleSql`${roadmapSummaries.weekOf} = ${weekOfStr}`
// or for ordering:
.orderBy(sql`createdAt desc`)
```

### SELECT — raw SQL count

```typescript
.select({ count: sql<number>`count(*)` })
```

### INSERT and get insertId

```typescript
export async function createItem(data: InsertItem): Promise<number> {
  const db = await getDb();
  if (!db) throw new Error("Database not available");
  const result = await db.insert(items).values(data);
  return (result[0] as any).insertId as number;
}
```

### UPDATE — scoped by id + clientId

```typescript
export async function updateItem(id: number, clientId: number, data: Partial<InsertItem>) {
  const db = await getDb();
  if (!db) throw new Error("Database not available");
  await db
    .update(items)
    .set(data)
    .where(and(eq(items.id, id), eq(items.clientId, clientId)));
}
```

### INSERT … ON DUPLICATE KEY UPDATE (upsert by unique column)

```typescript
await db
  .insert(table)
  .values({ agencyId, ...data })
  .onDuplicateKeyUpdate({ set: { field1: data.field1, field2: data.field2 } });
```

### DELETE — scoped by id + clientId

```typescript
await db
  .delete(items)
  .where(and(eq(items.id, id), eq(items.clientId, clientId)));
```

### DELETE + INSERT (replace pattern, e.g. roadmap summaries)

```typescript
// Delete the old version first, then insert the new one:
await db.delete(roadmapSummaries).where(and(
  eq(roadmapSummaries.clientId, data.clientId),
  drizzleSql`${roadmapSummaries.weekOf} = ${weekOfStr}`
));
await db.insert(roadmapSummaries).values(data);
```

### Upsert by business key (select-then-insert-or-update)

```typescript
const existing = await db
  .select()
  .from(notificationConfigs)
  .where(and(
    eq(notificationConfigs.clientId, data.clientId),
    eq(notificationConfigs.triggerType, data.triggerType)
  ))
  .limit(1);
if (existing.length > 0) {
  await db.update(notificationConfigs).set({ ... }).where(...);
} else {
  await db.insert(notificationConfigs).values(data);
}
```

### ID + clientId upsert (most common pattern for user-editable entities)

```typescript
if (data.id) {
  // Strip id and clientId from SET — they belong only in WHERE
  const { id: _id, clientId: _cid, ...updateFields } = data as any;
  await db.update(table).set(updateFields).where(
    and(eq(table.id, data.id), eq(table.clientId, data.clientId))
  );
} else {
  await db.insert(table).values(data);
}
```

### `withDbRetry` wrapper (use for critical writes)

```typescript
return withDbRetry(db =>
  db.select().from(items).where(eq(items.clientId, clientId))
);
```

---

## Query Safety Checklist

Before shipping any new query:

| Check | How to verify |
|---|---|
| Includes `clientId` scope | `eq(table.clientId, clientId)` in WHERE |
| Includes `agencyId` scope (if table has it) | `eq(table.agencyId, agencyId)` in WHERE |
| ID-by-id lookups include clientId | `and(eq(table.id, id), eq(table.clientId, clientId))` |
| No raw string interpolation in SQL | Use Drizzle parameterized queries; only use `sql\`...\`` for non-injectable expressions |
| LIKE inputs are escaped | `query.replace(/[%_\\]/g, "\\$&")` |
| `getDb()` null-guard present | Check `if (!db) return []` / `return undefined` / `throw` as appropriate |

---

## Existing Query Functions in `src/server/db.ts`

A quick reference index of the ~90 functions already in `db.ts`:

**Users:** `upsertUser`, `getUserByOpenId`, `getUserById`, `updateUserClientId`, `getUserByEmail`, `deleteUserById`, `getAllUsers`

**Clients:** `getAllClients`, `getTopLevelClients`, `getSubClients`, `getClientById`, `createClient`, `updateClient`

**Client Integrations:** `getClientIntegration`, `upsertClientIntegration`

**GEO Citations:** `getCitationsByClientId`, `upsertCitation`, `deleteCitation`

**CRO Tests:** `getCroTestsByClientId`, `upsertCroTest`, `deleteCroTest`

**Client Requests:** `getRequestsByClientId`, `createClientRequest`, `updateClientRequestMondayId`

**Reddit Mentions:** `getRedditMentionsByClientId`, `upsertRedditMention`, `deleteRedditMention`

**Keyword Rankings:** `getKeywordRankingsByClientId`, `upsertKeywordRanking`, `recordKeywordRankingHistory`, `getKeywordRankingHistory`, `getAllKeywordRankingHistory`, `bulkUpsertKeywordRankings`, `deleteKeywordRanking`

**Approvals:** `getApprovalsByClientId`, `getApprovalById`, `createApproval`, `updateApproval`

**Notification Configs:** `getNotificationConfigsByClientId`, `upsertNotificationConfig`

**Notifications:** `getNotificationsByClientAndUser`, `createNotification`, `markNotificationRead`, `markAllNotificationsRead`, `getUnreadNotificationCount`

**Campaign Sprints:** `getSprintsByClientId`, `getSprintById`, `createSprint`, `updateSprint`, `deleteSprint`

**Campaign Items:** `getCampaignItemsByClientId`, `getCampaignItemsBySprintId`, `getCampaignItemById`, `createCampaignItem`, `updateCampaignItem`, `deleteCampaignItem`, `getCampaignItemsForRoadmap`

**Share Links:** `getShareLinksByClientId`, `getShareLinkByToken`, `createShareLink`, `deactivateShareLink`

**Timeline Events:** `getTimelineEventsByClientId`, `upsertTimelineEvent`, `deleteTimelineEvent`

**Slack Tasks:** `getSlackTasksByClientId`, `createSlackTask`, `updateSlackTask`

**Roadmap Summaries:** `getRoadmapSummary`, `saveRoadmapSummary`

**SEO:** `getBacklinksByClientId`, `createBacklink`, `updateBacklink`, `deleteBacklink`, `getBlogPostsByClientId`, `createBlogPost`, `updateBlogPost`, `deleteBlogPost`

**Content Approvals:** `getContentApprovalsByClientId`, `createContentApproval`, `updateContentApproval`, `deleteContentApproval`

**Manual Tasks:** `getManualTasksByClientId`, `createManualTask`, `updateManualTask`, `deleteManualTask`

**Notification Settings:** `getAllNotificationSettings`, `upsertNotificationSetting`

**Approval Tokens:** `createApprovalToken`, `getApprovalTokenByToken`, `markApprovalTokenUsed`, `getClientIdForEntity`

**Approval Comments:** `getApprovalComments`, `createApprovalComment`

**Call Recording Integrations:** `getCallRecordingIntegrationsByClientId`, `getCallRecordingIntegrationById`, `upsertCallRecordingIntegration`, `updateCallRecordingIntegration`, `deleteCallRecordingIntegration`

**Call Recordings:** `getCallRecordingsByClientId`, `getCallRecordingById`, `getLatestCallRecordingDate`, `getCallRecordingsSentimentAvg`, `getCallRecordingIntelligence`, `searchCallRecordings`, `findClientIdByAttendeeEmails`

**Admin Whitelist:** `getAdminWhitelist`, `isEmailInAdminWhitelist`, `addEmailToAdminWhitelist`, `removeEmailFromAdminWhitelist`

**Google/Meta Tokens:** `getAgencyGoogleToken`, `upsertAgencyGoogleToken`, `deleteAgencyGoogleToken`, `getAgencyMetaToken`, `upsertAgencyMetaToken`, `deleteAgencyMetaToken`

**Watchdog / Signals:** `getSignalRegistry`, `getAgencyWatchdogRules`, `upsertAgencyWatchdogRule`, `deleteAgencyWatchdogRule`, `addCustomSignal`, `deleteCustomSignal`, `upsertCustomSignalValue`, `getLatestCustomSignalValues`

**User Impersonation:** `startImpersonation`, `stopImpersonation`, `getImpersonatedAgency`
