# Skill: connection-management

## Purpose

Know every way to connect to the 8figure database (local and remote), how `DATABASE_URL` is parsed by the application, and how to configure `.env` correctly for each environment.

## When to use

- "How do I connect to the local database?"
- "How do I connect to TiDB Cloud?"
- "What is the DATABASE_URL format?"
- "SSL is failing — how do I fix the connection string?"
- "Start MySQL locally"
- "Connect with the app user vs root"

---

## Local Development — MySQL 8.4 (Homebrew)

### Start / stop / status

```bash
brew services start mysql@8.4
brew services stop mysql@8.4
brew services info mysql@8.4
```

### Connect as root (no password — local dev only)

```bash
mysql -u root
```

### Connect as app user

```bash
mysql -u 8figure -p${DEV_DB_PASSWORD} 8figure_dev
```

### Local `.env` DATABASE_URL

```
DATABASE_URL=mysql://8figure:${DEV_DB_PASSWORD}@127.0.0.1:3306/8figure_dev
```

No SSL parameter needed — plaintext is fine on loopback.

### Useful diagnostic queries (local)

```sql
SHOW DATABASES;
USE 8figure_dev;
SHOW TABLES;
SHOW CREATE TABLE users\G
DESCRIBE metric_snapshots;
SHOW INDEX FROM metric_snapshots;
SELECT COUNT(*) FROM __drizzle_migrations;
```

---

## Remote — TiDB Cloud Serverless

### Connection details

| Property | Value |
|---|---|
| Host | `${TIDB_HOST}` |
| Port | `4000` |
| Username | `${TIDB_USER}` |
| SSL | Required |

### Connect via CLI (with SSL)

```bash
mysql \
  --host=${TIDB_HOST} \
  --port=4000 \
  --user="${TIDB_USER}" \
  --password \
  --ssl-mode=REQUIRED \
  DBNAME
```

### Remote `.env` DATABASE_URL format

```
DATABASE_URL=mysql://${TIDB_USER}:PASSWORD@${TIDB_HOST}:4000/DBNAME?ssl={"rejectUnauthorized":true}
```

> **Security:** Never commit credentials to the repo. Store in `.env` (gitignored).

---

## How the Application Parses `DATABASE_URL`

Source: `src/server/db.ts` → `createPool()`

1. Strips any `?...` query string from the URL to get `baseUrl`
2. Extracts `?ssl=...` param and JSON-parses it as `sslConfig`
3. Calls `mysql.createPool({ uri: baseUrl, ssl: sslConfig, ... })`

This means:
- **Local (no `?ssl`):** `sslConfig` is `undefined` → plaintext connection
- **TiDB (with `?ssl={"rejectUnauthorized":true}`):** SSL enforced

Pool settings:

```typescript
{
  connectionLimit: 10,
  waitForConnections: true,
  queueLimit: 0,
  enableKeepAlive: true,
  keepAliveInitialDelay: 0
}
```

The pool auto-resets on `ECONNRESET`. `withDbRetry()` wraps all query calls and retries once transparently.

---

## Drizzle CLI Connections

`src/drizzle.config.ts` reads `DATABASE_URL` directly:

```bash
# Generate a migration (after schema change)
cd src && DATABASE_URL="$(grep DATABASE_URL ../.env | cut -d= -f2-)" pnpm drizzle-kit generate

# Apply pending migrations
cd src && DATABASE_URL="$(grep DATABASE_URL ../.env | cut -d= -f2-)" pnpm drizzle-kit migrate

# Open Drizzle Studio (browser-based DB UI)
cd src && DATABASE_URL="$(grep DATABASE_URL ../.env | cut -d= -f2-)" pnpm drizzle-kit studio
```

To target the remote TiDB database instead, temporarily set `DATABASE_URL` to the TiDB URL before running the command.

---

## Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| `ECONNREFUSED 127.0.0.1:3306` | MySQL not running | `brew services start mysql@8.4` |
| `Access denied for user '8figure'` | Wrong password or user not created | `mysql -u root` → `ALTER USER '8figure'@'localhost' IDENTIFIED BY '${DEV_DB_PASSWORD}';` |
| `Unknown database '8figure_dev'` | DB not created | `mysql -u root -e "CREATE DATABASE 8figure_dev CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"` |
| `SSL connection error` (TiDB) | Missing `?ssl=...` in URL | Add `?ssl={"rejectUnauthorized":true}` to `DATABASE_URL` |
| `ECONNRESET` (TiDB after idle) | Sandbox hibernation | Already handled by `withDbRetry` — check logs for repeated resets |
| `ER_BAD_DB_ERROR` | Wrong DB name in URL | Verify `DATABASE_URL` has the correct database segment |

---

## Hard Rules

1. **Never hard-code credentials in source code.** Always read from `process.env.DATABASE_URL` or `.env`.
2. **Do not include `.env` in git.** It is listed in `.gitignore`.
3. **When switching between local and remote:** update only `DATABASE_URL` in `.env` — nothing else in the codebase changes.
