# 8FA-DATA-08 — Backup, restore, and disaster recovery

**Stack:** MySQL 8 (managed — typically RDS / Aurora MySQL or equivalent) used by all of `src/server/`
**Applies to:** changes to backup configuration, restore procedures, retention policies, or disaster recovery plans.

## Intent

8FA-DATA-05 covers data lifecycle and retention. This shard addresses the operational procedures for **backup, restore, and disaster recovery** — ensuring data can be recovered after failures, corruption, or accidental deletion, and that the recovery procedure has actually been tested in the last quarter.

## MySQL backup

### Automated backups

1. **Managed-MySQL automated backups** (RDS / Aurora / Cloud SQL / equivalent) MUST be enabled with a retention period of at least 7 days (14 days for production).
2. **Point-in-time recovery (PITR)** must be available. The team must know how to initiate a PITR restore and the expected recovery time. Document this in the operational runbook (not in `.cursor`).
3. **Manual snapshots** SHOULD be taken before high-risk operations: schema migrations on > 100k-row tables, bulk data changes, tenant data deletions, expand-then-contract column drops (8FA-DATA-01).

### Restore testing

1. **Quarterly restore test:** at least once per quarter, restore a production backup to a non-production environment and verify data integrity.
2. **Verification checklist:** after restore, verify row counts on critical tables (`agencies`, `clients`, `users`, `integrations`, `signals`, `agentRuns`), run application smoke tests, and confirm tenant data isolation (8FA-SEC-02) is intact.
3. **Document the restore procedure**, including: how to initiate, expected duration, DNS / config changes needed, and post-restore validation steps. Backups that are never tested are not backups.

## Restore order and consistency

When a disaster requires a full restore, restore in this order:

1. **MySQL primary** — the authoritative store for all 8figure data.
2. **Read replicas** — restore / re-create from the primary (8FA-DATA-07).
3. **Application services** — start `src/server/` against the restored DB; allow inbound webhooks to begin re-delivery (8FA-INTEGRATIONS-01 webhook handlers are idempotent on `(partnerSlug, eventId)`, so partner re-drives are safe).
4. **Background jobs / agents** — re-enable cron schedules; the canonical-key upsert pattern from 8FA-INTEGRATIONS-01 rule 15 makes a re-run safe.

### RPO / RTO

Document the maximum acceptable data loss (RPO) and recovery time (RTO) for the production database:

| Metric | Target | Rationale |
|--------|--------|-----------|
| RPO (data loss) | < 5 minutes | Transactional data, integration credentials, cron state |
| RTO (recovery time) | < 1 hour | Customers expect outage notices but resolution within the hour |

Numbers above are starting targets — the operational runbook owns the SLA-of-record. If RPO / RTO change, this shard's table is updated as part of that decision.

## DR testing

### Frequency

- **Full DR drill:** at least annually, simulate a complete data loss scenario and execute the recovery plan end-to-end.
- **Partial restore test:** quarterly, restore a single critical table (or PITR to a recent timestamp) to verify tooling and procedures work.

### DR runbook contents

The DR runbook (stored in operational docs, not in `.cursor`) MUST include:

1. Contact list and escalation path.
2. Step-by-step restore procedure for MySQL (managed) and any cache / Redis / file-storage tier in use.
3. Expected recovery time per component.
4. Post-restore validation checklist (tenant isolation, integration credential validity, webhook ack health, cron resumption).
5. Customer-communication template.
6. Lessons learned from previous drills.

## 8figure-specific guidance

- **Tenant data deletion** (GDPR / CCPA requests) is covered by 8FA-DATA-05. Old backups containing already-deleted PII are a known limitation — the deletion response to the requestor MUST acknowledge this and reference the backup retention period.
- **Credential restore:** after a DR event, partner OAuth tokens may have rotated, vault entries may need re-resolution (8FA-SEC-08), and inbound webhook signing keys may have been re-issued. Include credential verification in the post-restore checklist.
- **Cron / agent restart:** when the application returns, agents and cron jobs that follow 8FA-INTEGRATIONS-01 rule 15 (canonical-key upsert) and rule 16 (advisory lock) are safe to start back up. Verify the `jobFailures` table for entries created during the outage and triage them as part of the post-incident review.

## Companions

- **8FA-DATA-01** — data store overview, single-store discipline.
- **8FA-DATA-02** — MySQL schema and migration patterns (which large schema operations should be preceded by a manual snapshot).
- **8FA-DATA-05** — data lifecycle, retention, and PII deletion (the front half of the same picture).
- **8FA-DATA-07** — connection management, read-replica routing.
- **8FA-DRIZZLE-01** — Drizzle migration discipline; restore must be paired with the right migration version.
- **8FA-INTEGRATIONS-01** — webhook + cron idempotency (what makes the post-restore restart safe).
- **8FA-SEC-02** — tenant isolation verification after restore.
- **8FA-SEC-08** — secrets / credential recovery after DR.
- **8FA-OBS-01** — structured events emitted during restore so the timeline can be reconstructed.
