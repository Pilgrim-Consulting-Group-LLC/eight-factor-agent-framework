# Skill: devops-logs

## Purpose

Retrieve and interpret pod logs, diagnose crashes (CrashLoopBackOff, OOMKilled, Error), and surface the root cause.

## When to use

When the user says "show me the logs", "what's crashing", "pod is failing", "CrashLoopBackOff", "the API is down", or after a failed deploy.

---

## Namespace → App map

| Namespace | App | URL |
|---|---|---|
| `studiocommander-staging` | SC Frontend SPA | `staging.studiocommander.app` |
| `dashboard-frontend` | Dashboard Frontend SPA | `dash.studiocommander.info` |
| `dashboard` | Dashboard API | `dash-api.studiocommander.info` |
| `newday` | New Day API | `api.studiocommander.info` |

---

## Steps

### Step 1 — Identify failing pods

```bash
kubectl get pods -A | grep -v Running | grep -v Completed
```

Then narrow to the specific namespace:
```bash
kubectl get pods -n <namespace>
```

Note the pod name and status (e.g. `CrashLoopBackOff`, `Error`, `OOMKilled`).

---

### Step 2 — Get current logs

```bash
kubectl logs <pod-name> -n <namespace> --tail=100
```

If the container has multiple containers:
```bash
kubectl logs <pod-name> -n <namespace> -c <container-name> --tail=100
```

---

### Step 3 — Get previous container logs (most useful for CrashLoopBackOff)

```bash
kubectl logs <pod-name> -n <namespace> --previous --tail=100
```

> Always check `--previous` for CrashLoopBackOff — the running container often has no output.

---

### Step 4 — Describe the pod for events

```bash
kubectl describe pod <pod-name> -n <namespace>
```

Check the **Events** section at the bottom for:
- `OOMKilled` → increase memory limit in Helm values
- `Back-off pulling image` → ACR auth issue or wrong image tag
- `Liveness probe failed` → app not ready on port 80

---

### Step 5 — Diagnose common patterns

| Log pattern | Cause | Fix |
|---|---|---|
| `Now listening on: http://localhost:5000` | Missing `ENV ASPNETCORE_URLS=http://+:80` | Patch Dockerfile; rebuild |
| `libgssapi_krb5.so.2: cannot open shared object file` | Missing Kerberos lib | Add `RUN apt-get install -y libgssapi-krb5-2` to Dockerfile |
| `Connection string is not valid` | Wrong DB connection string format | Ensure PostgreSQL (Npgsql) format: `Host=...;Database=...;Username=...;Password=...;SSL Mode=Require` |
| `No route to host` / `Connection refused` on DB | Firewall or wrong host | Check `az postgres flexible-server firewall-rule list`; verify FQDN in secret |
| `Invalid license` | ABP Zero license validation | Set `AbpZeroLicenseCode` to empty string in secret (not enforced in staging) |
| `Failed to verify webhook` / OIDC errors | OIDC config mismatch | Check `Authentication__JwtBearer__SecurityKey` in secret |

---

### Step 6 — GitHub Actions logs (if deploy failed before pod started)

```bash
# List recent runs
gh run list --repo Pilgrim-Consulting-Group-LLC/dashboard --limit 5
gh run list --repo Pilgrim-Consulting-Group-LLC/new-day-api --limit 5
gh run list --repo intrust/new-day --limit 5

# View failed job logs
gh run view <run-id> --log-failed --repo <repo>
```

---

### Step 7 — Ingress / TLS issues

If the URL returns 503 or no response:
```bash
kubectl get ingress -A
kubectl describe ingress <name> -n <namespace>

# Check cert-manager
kubectl get certificate -n <namespace>
kubectl describe certificate <name> -n <namespace>
kubectl get events -n cert-manager | tail -20
```

---

### Step 8 — Follow live logs

```bash
kubectl logs -f <pod-name> -n <namespace>
```

Use Ctrl+C to stop.
