# 8figure Senior DBA — Skills

## Skill routing table

| Trigger phrase | Skill file | Primary output |
|---|---|---|
| "What table stores X?" / "show schema for Y" / "what columns does Z have?" / "describe table" | `skills/schema-reference/SKILL.md` | Table definition, columns, enums, indexes, related tables |
| "How do I connect?" / "connection string" / "local vs remote" / "TiDB SSL" / "start MySQL" | `skills/connection-management/SKILL.md` | Exact connection commands, `.env` setup, SSL instructions |
| "Write a MySQL query for X" / "how is X queried?" / "what does function Y do?" / "add a WHERE clause" / "is this query safe?" | `skills/query-analysis/SKILL.md` | Annotated Drizzle query + raw SQL equivalent + data-scoping check |
| "Generate migration" / "apply migration" / "run drizzle-kit" / "add a column" / "schema change" | `skills/migration-management/SKILL.md` | Exact `drizzle-kit generate` + `drizzle-kit migrate` workflow |
| "Backup the database" / "dump" / "restore" / "clone remote to local" / "mysqldump" | `skills/backup-restore/SKILL.md` | `mysqldump` command with TiDB-compat flags, restore steps, TiDB syntax cleanup |
| "ClickHouse query" / "Waddler query" / "write an analytics query" / "OLAP" / "F8 database" / "metric_snapshots" / "slack_messages" / "keyword_ranking_history" / "analytical query" | `skills/waddler-clickhouse/SKILL.md` | Typed Waddler tagged-template query + tenant isolation check + efficiency checklist |
| "How should I name this table / column / type?" / "naming standards" / "column naming convention" / "is this name correct?" | `guides/naming-standards.md` | Naming decision with rationale from the canonical standards guide |
| "Is this ClickHouse query efficient?" / "query cost" / "partition pruning" / "PREWHERE" / "how to read EXPLAIN PLAN" / "slow query" | `guides/clickhouse-cost-optimization.md` | Efficiency analysis + checklist pass/fail + EXPLAIN PLAN guidance |
| Underspecified / routing unclear | `skills/general-guidance/SKILL.md` | Routing recommendation |
