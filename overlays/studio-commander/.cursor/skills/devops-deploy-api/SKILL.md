# Skill: devops-deploy-api

## Purpose

Deploy or redeploy the Dashboard API or New Day API to AKS.

## When to use

When the user says "deploy the dashboard API", "deploy the new day API", "push the API", "release the API", or after merging into `release` or `main` on either API repo.

---

## Application Facts

### Dashboard API
| Property | Value |
|---|---|
| Local repo | `/Users/kennpalm/source/th/dashboard` |
| GitHub repo | `Pilgrim-Consulting-Group-LLC/dashboard` |
| Trigger branches | `release`, `main` |
| K8s namespace | `dashboard` |
| Helm release | `dashboard-api` |
| Helm chart | `deploy/helm/dashboard-api/` |
| URL | `https://dash-api.studiocommander.info` |

### New Day API
| Property | Value |
|---|---|
| Local repo | `/Users/kennpalm/source/new-day-api` |
| GitHub repo | `Pilgrim-Consulting-Group-LLC/new-day-api` |
| Trigger branches | `release`, `main` |
| K8s namespace | `newday` |
| Helm release | `newday-api` |
| Helm chart | `deploy/helm/newday-api/` |
| URL | `https://api.studiocommander.info` |

---

## Steps

### Step 1 — Identify the target API

Ask (or infer from context): **dashboard** or **newday**?

Set variables:
```bash
# For Dashboard API:
REPO_PATH=/Users/kennpalm/source/th/dashboard
GH_REPO=Pilgrim-Consulting-Group-LLC/dashboard
NS=dashboard
HELM_RELEASE=dashboard-api
URL=https://dash-api.studiocommander.info

# For New Day API:
REPO_PATH=/Users/kennpalm/source/new-day-api
GH_REPO=Pilgrim-Consulting-Group-LLC/new-day-api
NS=newday
HELM_RELEASE=newday-api
URL=https://api.studiocommander.info
```

---

### Step 2 — Auth check

```bash
az account show --query name -o tsv   # "Azure subscription 1"
gh auth status                         # "intrust"
az aks get-credentials --resource-group rg-sc-staging --name aks-sc-staging --overwrite-existing
```

---

### Step 3 — Check current state

```bash
cd "$REPO_PATH"
git status
git log --oneline -5
kubectl get pods -n "$NS"
```

---

### Step 4 — Push to trigger CI/CD

```bash
cd "$REPO_PATH"
git push origin main       # or: git push origin release
```

Force-redeploy without code change:
```bash
git commit --allow-empty -m "Force redeploy" && git push origin main
```

---

### Step 5 — Monitor CI/CD

```bash
sleep 12
gh run list --repo "$GH_REPO" --limit 3

# Watch live
gh run watch --repo "$GH_REPO"
```

---

### Step 6 — Verify

```bash
kubectl rollout status deployment -n "$NS" --timeout=5m
kubectl get pods -n "$NS"
curl -sk -o /dev/null -w "HTTP: %{http_code}\n" "$URL/"

# Auth smoke test (ABP Zero default creds)
curl -s -X POST "${URL}/api/TokenAuth/Authenticate" \
  -H "Content-Type: application/json" \
  -d '{"userNameOrEmailAddress":"admin","password":"123qwe"}' \
  | python3 -c "import sys,json; d=json.load(sys.stdin); print('Login:', d['success'])"
```

---

### Step 7 — If CI/CD fails

1. `gh run view <run-id> --log-failed --repo "$GH_REPO"`
2. Common failure modes and fixes:

| Error | Fix |
|---|---|
| `NETSDK1152` duplicate publish files | Pin all references to the same package version |
| `AADSTS700213` OIDC subject mismatch | Remove `environment:` from workflow job; ensure federated credential covers the branch |
| Pod `CrashLoopBackOff` | Run `devops-logs` skill to diagnose |
| `context deadline exceeded` in Helm wait | Pod not ready in 10m — check logs, likely config/startup error |
| Migrator Job fails | Check DB connectivity: firewall rules, connection string format (must be Npgsql/PostgreSQL) |

---

### Step 8 — If K8s secrets or ConfigMap need updating

```bash
# Dashboard API — update secret
kubectl create secret generic dashboard-api-secrets \
  --namespace dashboard \
  --from-literal=ConnectionStrings__Default="<pg-conn>" \
  --from-literal=TalkToYourData__OpenAI__ApiKey="<key>" \
  --from-literal=AbpZeroLicenseCode="" \
  --from-literal=Authentication__JwtBearer__SecurityKey="<jwt-key>" \
  --dry-run=client -o yaml | kubectl apply -f -

# New Day API — update secret
kubectl create secret generic newday-api-secrets \
  --namespace newday \
  --from-literal=ConnectionStrings__Default="<pg-conn>" \
  --from-literal=AbpZeroLicenseCode="" \
  --from-literal=Authentication__JwtBearer__SecurityKey="<jwt-key>" \
  --dry-run=client -o yaml | kubectl apply -f -

# Restart pod to pick up new secret
kubectl rollout restart deployment -n "$NS"
```
