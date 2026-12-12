# Skill: general-guidance

## Purpose

Catch-all for DBA requests that don't clearly match a more specific skill. Diagnoses the request and routes to the correct skill, or provides direct guidance for simple one-off questions.

## When to use

- Request is unclear
- Question spans multiple skills (e.g. "how does the database work overall?")
- Quick diagnostic question that doesn't warrant a full skill

---

## Routing decision tree

```
Is the question about a specific table, column, or enum?
  → schema-reference

Is the question about connecting (local, remote, SSL, DATABASE_URL)?
  → connection-management

Is the question about writing, reading, or auditing a Drizzle query?
  → query-analysis

Is the question about adding a column, creating a table, or running drizzle-kit?
  → migration-management

Is the question about backing up, restoring, or dumping the database?
  → backup-restore

None of the above → answer directly with the guidance below
```

---

## Quick-reference answers for common one-liners

### "How many tables are in the 8figure database?"
55 tables (as of the current schema in `src/drizzle/schema.ts`), plus `__drizzle_migrations`.

### "What's the primary key type used?"
`int` auto-increment for nearly all tables. Exception: `user_impersonation` uses `userId` as the PK (no auto-increment).

### "How do I find out what's in a table right now?"

```bash
mysql -u 8figure -p${DEV_DB_PASSWORD} 8figure_dev -e "SELECT * FROM table_name LIMIT 10\G"
```

### "Does Drizzle enforce foreign keys?"
No. Drizzle defines relationships through column naming conventions (`clientId`, `agencyId`) but does not emit `FOREIGN KEY` constraints. Referential integrity is enforced at the application layer in `db.ts`.

### "What character set does the database use?"
`utf8mb4` with `utf8mb4_unicode_ci` collation — set at database creation time.

### "How do I see what migrations have been applied?"

```bash
mysql -u 8figure -p${DEV_DB_PASSWORD} 8figure_dev \
  -e "SELECT id, hash, FROM_UNIXTIME(created_at/1000) AS applied_at FROM __drizzle_migrations ORDER BY id;"
```

### "How do I check table sizes?"

```sql
SELECT
  TABLE_NAME,
  ROUND(DATA_LENGTH / 1024 / 1024, 2) AS data_mb,
  ROUND(INDEX_LENGTH / 1024 / 1024, 2) AS index_mb,
  TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = '8figure_dev'
ORDER BY DATA_LENGTH DESC;
```

### "What indexes exist?"

```sql
SHOW INDEX FROM metric_snapshots;
-- or for all tables:
SELECT TABLE_NAME, INDEX_NAME, COLUMN_NAME, NON_UNIQUE
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = '8figure_dev'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;
```

### "What are the JSON columns?"

Tables with JSON columns: `users` (notificationPreferences), `clients` (services), `client_integrations` (taskIntegrationExtraConfig), `client_health_snapshots` (signals, upsellSignals), `client_bible` (reportingContacts), `clientProfiles` (serviceTypes, reportRecipients), `clientKpis` (secondaryKpis, croMetrics, geoSeoMetrics, ecomMetrics, industryBenchmarks, strongMonths, weakMonths), `clientHistory` (tags), `clientActiveStatus` (openIssues, recentWins), `clientMeetingNotes` (attendeesInternal, attendeesClient, actionItems, decisions), `agencyVoice` (toneAdjectives, avoidWords, preferredWords), `serviceMethodologies` (newHireTop5, commonClientQuestions), `reports` (executiveSummary, metadata), `report_sections` (dataJson), `report_templates` (sections), `campaign_items` (—), `agencyUsers` (assignedClientIds), `slack_messages` (atRiskPhrases), `call_recordings` (attendees, transcriptSegments, actionItems, topics, speakerAnalytics, crmMatches, rawPayload), `email_threads` (toAddresses, ccAddresses), `email_routing_configs` (senderDomains, contactEmails), `agent_definitions` (config), `alert_history` (metadata), `mcpAccessTokens` (scopes), `integration_sync_cache` (—, payload is longtext not JSON), `client_chart_configs` (metrics), `notification_preferences` (clientEmailRecipients), `onboarding_checklist_items` (—), `calendar_events` (attendeesInternal, attendeesClient), `clientCommPrefs` (—), `call_recording_integrations` (extraFields), `agency_signal_overrides` (—)

### "What are the `longtext` columns?" (large payloads)

`call_recordings.transcriptText`, `call_recordings.summaryMarkdown`, `email_threads.bodyText`, `email_threads.bodyTextRaw`, `integration_sync_cache.payload`

---

## Deep links

- Schema: `src/drizzle/schema.ts`
- Query layer: `src/server/db.ts`
- Drizzle config: `src/drizzle.config.ts`
- Standards: `8FA-DRIZZLE-*`, `8FA-DATA-*`, `8FA-SEC-02` (tenancy isolation)
