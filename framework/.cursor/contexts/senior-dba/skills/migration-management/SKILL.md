# Skill: migration-management

## Purpose

Manage all Drizzle ORM schema changes: generate migration files, apply them to the local or remote database, inspect migration state, and handle common problems.

## When to use

- "Add a column to table X"
- "Create a new table"
- "Run pending migrations"
- "Generate a migration after schema change"
- "What migrations have been applied?"
- "Migration failed — how do I fix it?"

---

## Non-negotiables

1. **Never hand-write `ALTER TABLE` in application code.** All schema changes go through `drizzle-kit generate` → `drizzle-kit migrate`.
2. **Edit `src/drizzle/schema.ts` first**, then generate. Never edit `.sql` migration files after they are generated (they are immutable history).
3. **The `__drizzle_migrations` table is sacred.** Never manually insert, update, or delete rows from it.
4. **Always back up before running migrations on production / remote.** See the backup-restore skill.
5. **`DATABASE_URL` must be set.** `drizzle.config.ts` reads it directly — no `DATABASE_URL` = instant error.

---

## Standard Workflow

### Step 1 — Modify `src/drizzle/schema.ts`

Add, rename, or modify the table/column/index definitions. Examples:

**Add a nullable column:**
```typescript
newColumn: varchar("newColumn", { length: 255 }),
```

**Add a non-null column with default:**
```typescript
isEnabled: boolean("isEnabled").default(true).notNull(),
```

**Add a new table:**
```typescript
export const myTable = mysqlTable("my_table", {
  id: int("id").autoincrement().primaryKey(),
  agencyId: int("agencyId"),
  clientId: int("clientId").notNull(),
  name: varchar("name", { length: 255 }).notNull(),
  createdAt: timestamp("createdAt").defaultNow().notNull(),
  updatedAt: timestamp("updatedAt").defaultNow().onUpdateNow().notNull(),
});
export type MyTable = typeof myTable.$inferSelect;
export type InsertMyTable = typeof myTable.$inferInsert;
```

### Step 2 — Generate the migration

```bash
cd src && DATABASE_URL="$(grep DATABASE_URL ../.env | cut -d= -f2-)" pnpm drizzle-kit generate
```

This creates a new numbered `.sql` file in `src/drizzle/` (e.g. `0055_something.sql`).

**Review** the generated SQL before applying — confirm it matches your intent.

### Step 3 — Apply the migration

```bash
cd src && DATABASE_URL="$(grep DATABASE_URL ../.env | cut -d= -f2-)" pnpm drizzle-kit migrate
```

This runs any `.sql` files in `src/drizzle/` that haven't yet been recorded in `__drizzle_migrations`.

### Step 4 — Verify

```bash
mysql -u 8figure -p${DEV_DB_PASSWORD} 8figure_dev -e "DESCRIBE my_table;"
# or check migration history:
mysql -u 8figure -p${DEV_DB_PASSWORD} 8figure_dev -e "SELECT * FROM __drizzle_migrations ORDER BY id DESC LIMIT 5;"
```

---

## Applying to Remote TiDB

Same commands, just with the TiDB `DATABASE_URL`:

```bash
cd src && DATABASE_URL="mysql://USER:PASSWORD@${TIDB_HOST}:4000/DBNAME?ssl={\"rejectUnauthorized\":true}" pnpm drizzle-kit migrate
```

> **Best practice:** Back up the remote database first (see backup-restore skill). Migrations are irreversible without a restore.

---

## Drizzle Studio (Browser DB UI)

```bash
cd src && DATABASE_URL="$(grep DATABASE_URL ../.env | cut -d= -f2-)" pnpm drizzle-kit studio
```

Opens a local browser UI at `http://localhost:4983` for inspecting and editing data. Useful for verifying migration results.

---

## Migration History

Current migrations in `src/drizzle/` (55 total as of 2026-04-24):

```
0000_fuzzy_rafael_vega.sql       — initial schema
0001_milky_kid_colt.sql          ...
0002_perpetual_anthem.sql        ...
...
0054_volatile_next_avengers.sql  — latest applied
```

Check what's applied vs pending:

```sql
SELECT hash, created_at FROM __drizzle_migrations ORDER BY id;
```

---

## Common Problems

### "DATABASE_URL is required" error

```
Error: DATABASE_URL is required to run drizzle commands
```

**Fix:** Export `DATABASE_URL` before running drizzle-kit:

```bash
export DATABASE_URL="$(grep DATABASE_URL ../.env | cut -d= -f2-)"
pnpm drizzle-kit generate
```

### Migration generated but not applied

`drizzle-kit generate` only creates the `.sql` file. You must also run `drizzle-kit migrate` to apply it.

### "No config file found"

Run from `src/` directory — `drizzle.config.ts` is at `src/drizzle.config.ts`.

### Migration already applied on remote but not local

Manually insert the migration hash into local `__drizzle_migrations`:

```sql
-- Only if you are sure the schema state matches
INSERT INTO __drizzle_migrations (hash, created_at) VALUES ('migration-name-or-hash', UNIX_TIMESTAMP()*1000);
```

### TiDB: `/*T![clustered_index] CLUSTERED */` syntax error on MySQL

This is a TiDB-specific SQL comment that MySQL 8 doesn't understand. It only appears in `mysqldump` output from TiDB. Strip it before importing:

```bash
sed 's|/\*T!\[clustered_index\] CLUSTERED \*/||g' dump.sql > dump-clean.sql
```

### Schema out of sync after manual DB changes

Never manually `ALTER TABLE` — it causes the Drizzle schema and DB to diverge. If this happened:
1. Reflect the manual change in `schema.ts` to match the current DB state
2. Run `drizzle-kit generate` — it will produce a no-op migration (or small delta)
3. Apply with `drizzle-kit migrate`

---

## File-size ceiling reminder

`src/drizzle/schema.ts` is already very large (2460+ lines). When adding new tables, confirm the file stays under the 8FA-ARCH-03 hard limit of 500 LOC. If it exceeds this, split into domain-grouped sub-schemas (e.g. `schema-core.ts`, `schema-reporting.ts`) and re-export from an index.
