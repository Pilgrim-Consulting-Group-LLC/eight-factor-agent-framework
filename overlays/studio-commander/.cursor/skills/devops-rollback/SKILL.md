# Skill: devops-rollback

## Purpose

Roll back a Helm release to the previous (or a specific) working revision.

## When to use

When the user says "rollback", "undo the deploy", "revert to last good deploy", or when a deploy has broken the application and a fix is not immediately available.

---

## Helm Release → Namespace map

| Helm release | Namespace | App |
|---|---|---|
| `studiocommander-staging` | `studiocommander-staging` | SC Frontend SPA |
| `dashboard-frontend` | `dashboard-frontend` | Dashboard Frontend SPA |
| `dashboard-api` | `dashboard` | Dashboard API |
| `newday-api` | `newday` | New Day API |

---

## Steps

### Step 1 — Confirm auth

```bash
az account show --query name -o tsv          # "Azure subscription 1"
kubectl cluster-info 2>/dev/null | head -1   # aks-sc-staging
```

---

### Step 2 — Inspect release history

```bash
helm history <release-name> -n <namespace>
```

Example:
```bash
helm history dashboard-api -n dashboard
```

Output shows `REVISION`, `STATUS`, `DESCRIPTION`, and `UPDATED` for each deployment. Identify the last revision with `STATUS=deployed` that was working.

---

### Step 3 — Confirm with user

Before rolling back, confirm:
> "Rolling back `<release>` in `<namespace>` from revision `N` to revision `N-1`. Confirm?"

Do not proceed without user acknowledgement.

---

### Step 4 — Roll back

```bash
# Roll back to previous revision
helm rollback <release-name> -n <namespace>

# Roll back to a specific revision number
helm rollback <release-name> <revision-number> -n <namespace>
```

---

### Step 5 — Verify

```bash
kubectl rollout status deployment -n <namespace> --timeout=3m
kubectl get pods -n <namespace>
```

Then smoke test:
```bash
# Dashboard API
curl -sk -o /dev/null -w "dash-api: %{http_code}\n" https://dash-api.studiocommander.info/

# New Day API
curl -sk -o /dev/null -w "api: %{http_code}\n" https://api.studiocommander.info/

# Frontend
curl -sk -o /dev/null -w "frontend: %{http_code}\n" https://staging.studiocommander.app/
```

---

### Step 6 — Report to user

After rollback:
- Confirm which revision is now active: `helm history <release> -n <namespace> | tail -3`
- Note that the next CI/CD push will re-deploy the latest code — fix the root cause before merging

---

### Notes

- Rollback does **not** undo database migrations (EF Core migrations run as a pre-install Job). If a migration was destructive, restore from a DB backup.
- DB backups: Azure Database for PostgreSQL Flexible Server performs automatic daily backups with 7-day retention. Use the Azure portal or `az postgres flexible-server backup list` to list available backups.
