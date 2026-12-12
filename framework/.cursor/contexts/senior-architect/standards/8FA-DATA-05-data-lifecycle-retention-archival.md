# 8FA-DATA-05 — Data lifecycle, retention, and archival

**Stack:** MySQL 8 via Drizzle ORM 0.44 — `src/server/db/`, every module's `*.repo.ts`
**Evidence:** Data growth in `agencies`, `clients`, `signals`, `agentRuns`, `webhookEvents`, `idempotencyEntries`, `jobFailures`, `llmCostEvents`; compliance requirements (GDPR / CCPA); backup infrastructure (8FA-DATA-08).

## Intent

Ensure every table has a defined lifecycle from creation through retention and deletion — so storage costs are bounded, compliance obligations (GDPR / CCPA) are met, and incident-response queries don't hit a 50 GB log table that should have been pruned six months ago.

## Rules

### Retention policy

1. **Every table has a retention class.** When introducing a new table (8FA-DRIZZLE-01), the schema file's header comment MUST classify it as one of:
   - **Operational** — agencies, clients, users, integrations, credentials. Retained while the owning account is active + grace period.
   - **Event / signal** — `signals`, `agentRuns`, `webhookEvents`, `llmCostEvents`. Retained for a defined window (e.g. 12–24 months) appropriate to the product use case.
   - **Transient** — `idempotencyEntries`, `jobFailures`, `outboxEvents`, in-flight cron state. Retained for days to weeks.
   - **Compliance** — billing records, audit trails. Retained per legal / regulatory requirement (often 7 years).
2. **Document retention periods.** For each table or table group, document the retention period and the deletion mechanism (TTL job, scheduled cleanup agent, manual review). Keep the documentation alongside the schema file or in a central `DATA-RETENTION.md` referenced from this shard.
3. **Cleanup runs as a scheduled `ScheduledJob`.** MySQL has no built-in TTL; retention is enforced by per-module cleanup agents that follow 8FA-INTEGRATIONS-01 rules 15–17 — idempotent on a canonical key, advisory-locked, failures captured in `jobFailures`.
4. **Cleanup is bounded per run.** A retention job MUST NOT issue `DELETE FROM ... WHERE created_at < X` against a table with millions of rows; it deletes in **batches** (e.g. `LIMIT 10_000` per iteration with a small sleep) so it cannot lock the table or saturate the binlog.

### Backup

5. **Backup posture lives in 8FA-DATA-08.** This shard does not duplicate it. The cross-reference exists so retention work and DR work stay coordinated — shrinking a table's retention shrinks the backup surface; lengthening it grows it.

### Soft delete vs hard delete

6. **Soft delete for user-facing entities.** Use a `deletedAt` timestamp column rather than physical deletion for entities a human might want to restore (clients, integrations, scheduled reports). Repos exclude `deletedAt IS NOT NULL` in default reads; explicit `includeDeleted: true` flags are required to see soft-deleted rows.
7. **Hard delete for compliance.** GDPR / CCPA deletion requests require **physical removal** of the user's PII from the operational store. The deletion pipeline below is the canonical procedure.
8. **Tenant-scoped deletion.** Deletion MUST always be scoped to the requesting `agencyId` (and `clientId` when applicable). A migration / cleanup that runs `DELETE FROM <table> WHERE created_at < X` without a tenant predicate is a code-review block.

### PII deletion pipeline

When a GDPR / CCPA deletion request is received:

9. **Identify affected data via the PII data map.** Maintain a `PII-DATA-MAP.md` (or a comment block in `src/server/db/schema/index.ts`) enumerating every table column that holds PII (email, name, phone, IP, user-agent, free-text notes, transcripts of meetings / emails, LLM prompts containing user content, etc.). When a new PII-bearing column is added, the map MUST be updated in the same PR — this is a 8FA-DRIZZLE-01 review check.
10. **Execute deletion within a single transaction per tenant.** A deletion service method:
    - Walks the PII map for every column scoped to the requesting `agencyId` / `clientId` / `userId`.
    - Issues `UPDATE ... SET <piiCol> = NULL` for nullable PII columns (preserving non-PII fields and FK relationships) **or** `DELETE` where the row is entirely PII.
    - Records the deletion request, the affected tables, the row counts, and the verification result in a `complianceDeletionLog` table — without storing the deleted PII itself.
11. **Verify.** After the transaction commits, run a verification query confirming no remaining rows hold PII for the deleted identity. The verification result is part of the response to the requestor.
12. **Backups note.** Communicate to the requestor that PII may persist in **encrypted backups** until those backups expire per the backup retention policy (8FA-DATA-08). This is a documented limitation, not an exception.

## Verification (PR-reviewable)

- [ ] Every new table has a documented retention class + period in the schema file header.
- [ ] Tables with bounded retention have a corresponding `*.cleanup.agent.ts` (or a documented manual review cadence) that follows 8FA-INTEGRATIONS-01 job-discipline rules.
- [ ] Cleanup jobs delete in bounded batches; no unbounded `DELETE` on > 100k-row tables.
- [ ] Soft-delete columns (`deletedAt`) are present on user-restorable entities; reads exclude soft-deleted rows by default.
- [ ] PII columns added in this PR are listed in the PII data map.
- [ ] Tenant-scoped predicates (`agencyId`, `clientId`, `userId`) appear in every deletion / cleanup query.
- [ ] If the change touches the PII deletion pipeline, the verification step is updated.

## Companions

- **8FA-DATA-01** — data store overview, write ownership.
- **8FA-DATA-02** — MySQL schema design (retention column conventions).
- **8FA-DATA-08** — backup, restore, disaster recovery (the other half of the lifecycle picture).
- **8FA-DRIZZLE-01** — repo / schema discipline; PII map updated as part of schema PRs.
- **8FA-INTEGRATIONS-01** — the cleanup job pattern (`ScheduledJob` port, advisory locks, failure capture).
- **8FA-NODE-06** — bounded concurrency for cleanup batches.
- **8FA-SEC-02** — tenant scoping on every deletion query.
- **8FA-SEC-04** — PII handling, logging hygiene, redaction rules for the compliance log.
- **8FA-OBS-01** — every cleanup run emits structured events (`cron.<slug>.complete`) so retention coverage is observable.
