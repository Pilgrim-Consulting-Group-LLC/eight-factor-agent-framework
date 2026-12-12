# Skill: backup-restore

## Purpose

Back up and restore the 8figure MySQL database — locally and from/to the remote TiDB Cloud instance. Includes `mysqldump` syntax, TiDB-specific compatibility fixes, and restore steps.

## When to use

- "Back up the database"
- "Dump the production database"
- "Restore from a backup"
- "Clone remote to local"
- "mysqldump TiDB"

---

## Non-negotiables

1. **Always back up before running migrations on a non-dev database.**
2. **Keep backup files outside the repo.** Store in `/tmp/` for ephemeral use or `~/backups/` for longer retention. Never commit SQL dumps to git.
3. **Redact credentials** when sharing backup commands in documentation.
4. **TiDB dumps need cleanup** before importing into MySQL 8 — see the TiDB syntax cleanup step below.

---

## Backup: Local MySQL

### Full database dump

```bash
mysqldump \
  --host=127.0.0.1 \
  --port=3306 \
  --user=8figure \
  --password=${DEV_DB_PASSWORD} \
  --no-tablespaces \
  --set-gtid-purged=OFF \
  --column-statistics=0 \
  --single-transaction \
  --routines \
  --triggers \
  8figure_dev \
  > ~/backups/8figure_dev_$(date +%Y%m%d_%H%M%S).sql
```

### Single-table dump

```bash
mysqldump \
  --host=127.0.0.1 \
  --user=8figure \
  --password=${DEV_DB_PASSWORD} \
  --no-tablespaces \
  --column-statistics=0 \
  --single-transaction \
  8figure_dev metric_snapshots \
  > ~/backups/metric_snapshots_$(date +%Y%m%d).sql
```

---

## Backup: Remote TiDB Cloud

```bash
mysqldump \
  --host=${TIDB_HOST} \
  --port=4000 \
  --user="${TIDB_USER}" \
  --password="REDACTED" \
  --ssl-mode=REQUIRED \
  --no-tablespaces \
  --set-gtid-purged=OFF \
  --column-statistics=0 \
  --single-transaction \
  --routines \
  --triggers \
  --databases DBNAME \
  > ~/backups/tidb_$(date +%Y%m%d_%H%M%S).sql 2>/dev/null
```

> The `2>/dev/null` suppresses the `[Warning] Using a password on the command line interface` message. To keep warnings, remove it.

### Important `mysqldump` flags explained

| Flag | Why |
|---|---|
| `--ssl-mode=REQUIRED` | TiDB Cloud requires TLS |
| `--no-tablespaces` | Avoids privilege errors when user lacks `PROCESS` |
| `--set-gtid-purged=OFF` | Prevents GTID-related errors on import |
| `--column-statistics=0` | Avoids `INFORMATION_SCHEMA.COLUMN_STATISTICS` errors on MySQL 8 client vs older servers |
| `--single-transaction` | Consistent snapshot without locking tables (InnoDB only) |

---

## TiDB → MySQL Cleanup (required before importing TiDB dumps into MySQL 8)

TiDB emits proprietary hints that MySQL 8 does not understand:

```bash
# Strip TiDB-specific clustered_index hint
sed 's|/\*T!\[clustered_index\] CLUSTERED \*/||g' dump.sql > dump-clean.sql

# Remove mysqldump warning lines (if 2>/dev/null was not used)
grep -v "^mysqldump:" dump-clean.sql > dump-final.sql

# Remap database name (if needed, e.g. TiDB auto-generated DB name → 8figure_dev)
sed 's|`THArZME7V4kaRfwapKZMos`|`8figure_dev`|g' dump-final.sql > dump-ready.sql
```

---

## Restore: Into Local MySQL

### Full restore (replaces existing data in 8figure_dev)

```bash
mysql -u root 8figure_dev < dump-ready.sql
```

### Restore a specific table (from a single-table dump)

```bash
mysql -u 8figure -p${DEV_DB_PASSWORD} 8figure_dev < metric_snapshots.sql
```

### Verify restore

```bash
mysql -u 8figure -p${DEV_DB_PASSWORD} 8figure_dev -e "
  SELECT TABLE_NAME, TABLE_ROWS
  FROM information_schema.TABLES
  WHERE TABLE_SCHEMA = '8figure_dev'
  ORDER BY TABLE_NAME;
"
```

---

## Clone Remote → Local (full workflow)

This is what was done on 2026-04-24 to clone TiDB Cloud into the local dev database:

```bash
# 1. Dump from TiDB
mkdir -p /tmp/tidb-backup
mysqldump \
  --host=${TIDB_HOST} \
  --port=4000 \
  --user="${TIDB_USER}" \
  --password="REDACTED" \
  --ssl-mode=REQUIRED \
  --no-tablespaces \
  --set-gtid-purged=OFF \
  --column-statistics=0 \
  --single-transaction \
  --routines \
  --triggers \
  --databases DBNAME \
  > /tmp/tidb-backup/dump.sql 2>/dev/null

# 2. Clean up TiDB-specific syntax
sed \
  -e 's|`TIDB_GENERATED_DB_NAME`|`8figure_dev`|g' \
  -e 's|/\*T!\[clustered_index\] CLUSTERED \*/||g' \
  -e '/^mysqldump:/d' \
  /tmp/tidb-backup/dump.sql \
  > /tmp/tidb-backup/dump-ready.sql

# 3. Import into local MySQL
mysql -u root 8figure_dev < /tmp/tidb-backup/dump-ready.sql

# 4. Verify
mysql -u root 8figure_dev -e "SELECT id, hash FROM __drizzle_migrations ORDER BY id;"
```

---

## Scheduled Backup (cron example)

```bash
# Add to crontab (daily at 2 AM):
0 2 * * * mysqldump --host=127.0.0.1 --user=8figure --password=${DEV_DB_PASSWORD} --no-tablespaces --column-statistics=0 --single-transaction 8figure_dev > ~/backups/8figure_dev_$(date +\%Y\%m\%d).sql
```

---

## Hard Rules

1. **Do not import a TiDB dump directly into MySQL without the cleanup step.** The `/*T![clustered_index] CLUSTERED */` hint will cause a syntax error.
2. **Check the dump file is non-empty before restoring.** A zero-byte dump means the connection or auth failed silently.
3. **Always restore into the correct database.** Confirm with `USE` statement in the dump or `mysql ... DBNAME < dump.sql`.
