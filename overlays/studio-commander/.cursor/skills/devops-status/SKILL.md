# Skill: devops-status

## Purpose

Check the health of all Studio Commander deployments in a single sweep: pods, TLS certs, ingress, and live HTTP endpoints.

## When to use

When the user says "what's the status", "is it up", "health check", "check the deployment", or after a deploy to confirm success.

---

## Steps

### Step 1 — Pod health

```bash
# All SC namespaces
kubectl get pods -n studiocommander-staging   # SC frontend
kubectl get pods -n dashboard-frontend        # Dashboard frontend
kubectl get pods -n dashboard                 # Dashboard API
kubectl get pods -n newday                    # New Day API
```

**What to look for:** `STATUS=Running`, `READY=1/1`, `RESTARTS=0` (or low).  
Flag any `CrashLoopBackOff`, `Error`, `Pending`, or high restart count — load `devops-logs` skill to investigate.

---

### Step 2 — TLS certificates

```bash
kubectl get certificate -n studiocommander-staging
kubectl get certificate -n dashboard-frontend
kubectl get certificate -n dashboard
kubectl get certificate -n newday
```

**Expected:** `READY=True` for all. If `False`, check cert-manager:
```bash
kubectl describe certificate <name> -n <namespace>
kubectl get challenges -A
```

---

### Step 3 — Ingress and LB IP

```bash
kubectl get ingress -A
kubectl get svc -n ingress-nginx ingress-nginx-controller \
  -o jsonpath='LB IP: {.status.loadBalancer.ingress[0].ip}{"\n"}'
```

**Expected LB IP:** `20.81.69.82`

---

### Step 4 — Helm release status

```bash
helm list -A --filter 'studiocommander-staging|dashboard-frontend|dashboard-api|newday-api'
```

**Expected:** all four releases `STATUS=deployed`.

---

### Step 5 — Live HTTP smoke test

```bash
echo "=== Live endpoint smoke tests ==="
for URL in \
  "https://staging.studiocommander.app/" \
  "https://dash.studiocommander.info/" \
  "https://dash-api.studiocommander.info/" \
  "https://api.studiocommander.info/"; do
  CODE=$(curl -sk -o /dev/null -w "%{http_code}" "$URL")
  echo "  $URL → HTTP $CODE"
done
```

**Expected codes:**
- SC frontend: `200`
- Dashboard frontend: `200`
- APIs: `302` (redirect to ABP login `/index.html`)

---

### Step 6 — Recent CI/CD runs

```bash
gh run list --repo intrust/new-day --limit 3
gh run list --repo Pilgrim-Consulting-Group-LLC/dashboard-frontend --limit 3
gh run list --repo Pilgrim-Consulting-Group-LLC/dashboard --limit 3
gh run list --repo Pilgrim-Consulting-Group-LLC/new-day-api --limit 3
```

---

### Step 7 — Summary report

Present a clean status table to the user:

| App | URL | Pod | TLS | HTTP | Last deploy |
|---|---|---|---|---|---|
| SC Frontend | staging.studiocommander.app | ✓/✗ | ✓/✗ | ✓/✗ | timestamp |
| Dashboard Frontend | dash.studiocommander.info | ✓/✗ | ✓/✗ | ✓/✗ | timestamp |
| Dashboard API | dash-api.studiocommander.info | ✓/✗ | ✓/✗ | ✓/✗ | timestamp |
| New Day API | api.studiocommander.info | ✓/✗ | ✓/✗ | ✓/✗ | timestamp |

Flag any ✗ with a recommended next step.
