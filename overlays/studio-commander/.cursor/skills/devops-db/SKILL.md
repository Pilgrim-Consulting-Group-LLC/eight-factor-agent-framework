# Skill: devops-db

## Purpose

Connect to Studio Commander PostgreSQL databases, run queries, check migration status, manage users, and administer the Azure PostgreSQL Flexible Servers.

## When to use

When the user says "connect to the database", "run a query", "check the DB", "show me the tables", "run migrations manually", or "add a DB user".

---

## Database Servers

| Server | FQDN | Database | Use |
|---|---|---|---|
| Dashboard API | `psql-dashboard-staging.postgres.database.azure.com` | `DashboardDb` | Dashboard API backend |
| New Day API | `psql-newday-staging.postgres.database.azure.com` | `NewDayDb` | New Day API backend |

**Admin credentials** are in `~/.zshrc`:
```bash
echo $SC_POSTGRES_URL      # psql-dashboard-staging.postgres.database.azure.com
echo $SC_POSTGRES_PORT     # 5432
echo $SC_POSTGRES_USER     # scadmin
echo $SC_POSTGRES_PASSWORD # <password>
```

**psql binary:** `/opt/homebrew/opt/libpq/bin/psql`

---

## Steps

### Step 1 — Load env vars

```bash
source ~/.zshrc
PSQL=/opt/homebrew/opt/libpq/bin/psql
```

---

### Step 2 — Connect

```bash
# Dashboard DB
PGPASSWORD="$SC_POSTGRES_PASSWORD" $PSQL \
  "host=$SC_POSTGRES_URL port=5432 dbname=DashboardDb user=$SC_POSTGRES_USER sslmode=require"

# New Day DB
PGPASSWORD="$SC_POSTGRES_PASSWORD" $PSQL \
  "host=psql-newday-staging.postgres.database.azure.com port=5432 dbname=NewDayDb user=$SC_POSTGRES_USER sslmode=require"
```

---

### Step 3 — Common queries

```sql
-- List all tables
\dt

-- Check EF Core migration history
SELECT * FROM "__EFMigrationsHistory" ORDER BY "MigrationId" DESC LIMIT 10;

-- Check row counts for key tables
SELECT relname AS table, n_live_tup AS rows
FROM pg_stat_user_tables
ORDER BY n_live_tup DESC
LIMIT 20;

-- Check active connections
SELECT pid, usename, application_name, state, query_start, query
FROM pg_stat_activity
WHERE state != 'idle'
ORDER BY query_start;

-- Kill a blocking connection
SELECT pg_terminate_backend(<pid>);
```

---

### Step 4 — Check pgvector extension

```sql
SELECT * FROM pg_extension WHERE extname = 'vector';
```

If missing (should not happen — set during provisioning):
```bash
az postgres flexible-server parameter set \
  --resource-group rg-sc-staging \
  --server-name psql-dashboard-staging \
  --name azure.extensions \
  --value vector
```

---

### Step 5 — Manage firewall rules (if local access is blocked)

```bash
MY_IP=$(curl -s https://api.ipify.org)

# Dashboard
az postgres flexible-server firewall-rule create \
  --resource-group rg-sc-staging \
  --name psql-dashboard-staging \
  --rule-name "LocalMachine" \
  --start-ip-address "$MY_IP" \
  --end-ip-address "$MY_IP"

# New Day
az postgres flexible-server firewall-rule create \
  --resource-group rg-sc-staging \
  --name psql-newday-staging \
  --rule-name "LocalMachine" \
  --start-ip-address "$MY_IP" \
  --end-ip-address "$MY_IP"
```

---

### Step 6 — Create a new DB user

```sql
-- Connect as scadmin first, then:
CREATE USER <username> WITH LOGIN PASSWORD '<password>';
GRANT CONNECT ON DATABASE "DashboardDb" TO <username>;
GRANT USAGE ON SCHEMA public TO <username>;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO <username>;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO <username>;
```

---

### Step 7 — Check Azure backup status

```bash
az postgres flexible-server backup list \
  --resource-group rg-sc-staging \
  --server-name psql-dashboard-staging \
  --output table
```

---

### Step 8 — Run migrations manually (if EF migrator job failed)

```bash
# From the local dashboard repo
cd /Users/kennpalm/source/th/dashboard/src/Prism.Migrator

# Set connection string
export ConnectionStrings__Default="Host=psql-dashboard-staging.postgres.database.azure.com;Database=DashboardDb;Username=prismadmin;Password=<app-password>;SSL Mode=Require;Trust Server Certificate=true"

dotnet run
```

> The migrator image in Kubernetes reads from `dashboard-api-secrets` / `newday-api-secrets`. To trigger it via Kubernetes, delete the old migrator job and let Helm re-run it on next deploy.
