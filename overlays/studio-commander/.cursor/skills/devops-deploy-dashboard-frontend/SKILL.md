# Skill: devops-deploy-dashboard-frontend

## Purpose

Deploy or redeploy the Dashboard Angular SPA to `https://dash.studiocommander.info`.

## When to use

When the user says "deploy the dashboard frontend", "deploy the dashboard Angular app", "deploy dash.studiocommander", "push the dashboard UI", or after making changes in `ai-reporting-framework-angular`.

---

## Application Facts

| Property | Value |
|---|---|
| Local repo | `/Users/kennpalm/source/th/ai-reporting-framework-angular` |
| Deploy remote | `pilgrim` → `https://github.com/Pilgrim-Consulting-Group-LLC/dashboard-frontend.git` |
| ⚠ Other remote | `origin` → `TechHalo-Labs/ai-reporting-framework-angular` ← **do NOT push here for deploys** |
| Trigger branches | `release`, `main` (push to `pilgrim`) |
| K8s namespace | `dashboard-frontend` |
| Helm release | `dashboard-frontend` |
| Helm chart path | `deploy/helm/dashboard-frontend/` |
| URL | `https://dash.studiocommander.info` |
| Health probe | `https://dash.studiocommander.info/healthz` |
| API it connects to | `https://dash-api.studiocommander.info` (in `src/assets/appconfig.k8s.json`) |
| Angular build config | `--configuration k8s` (uses `environment.k8s.ts` + `appconfig.k8s.json`) |

---

## Steps

### Step 1 — Auth check

```bash
az account show --query name -o tsv   # "Azure subscription 1"
gh auth status                         # "intrust"
```

---

### Step 2 — Verify remotes

```bash
cd /Users/kennpalm/source/th/ai-reporting-framework-angular
git remote -v
```

Expected output must include:
```
origin   https://github.com/TechHalo-Labs/ai-reporting-framework-angular.git
pilgrim  https://github.com/Pilgrim-Consulting-Group-LLC/dashboard-frontend.git
```

If `pilgrim` is missing:
```bash
git remote add pilgrim https://github.com/Pilgrim-Consulting-Group-LLC/dashboard-frontend.git
```

---

### Step 3 — Check branch and status

```bash
cd /Users/kennpalm/source/th/ai-reporting-framework-angular
git status
git log --oneline -5
git branch
```

---

### Step 4 — Push to pilgrim remote to trigger CI/CD

```bash
cd /Users/kennpalm/source/th/ai-reporting-framework-angular

# Push current branch as release (most common)
git push pilgrim HEAD:release

# Or push as main
git push pilgrim HEAD:main
```

Force-redeploy without code change:
```bash
git commit --allow-empty -m "Force redeploy"
git push pilgrim HEAD:release
```

---

### Step 5 — Monitor CI/CD run

```bash
sleep 12
gh run list --repo Pilgrim-Consulting-Group-LLC/dashboard-frontend --limit 3

# Watch live
gh run watch --repo Pilgrim-Consulting-Group-LLC/dashboard-frontend
```

The build job takes ~3 minutes (Angular compile) then deploy ~1 minute.

---

### Step 6 — Verify deployment

```bash
kubectl rollout status deployment/dashboard-frontend \
  -n dashboard-frontend \
  --timeout=5m

kubectl get pods -n dashboard-frontend
kubectl get certificate -n dashboard-frontend

# Health probe
curl -sk -o /dev/null -w "Health: %{http_code}\n" \
  https://dash.studiocommander.info/healthz

# App root
curl -sk -o /dev/null -w "App: %{http_code}\n" \
  https://dash.studiocommander.info/
```

**Expected:** both `HTTP 200`

---

### Step 7 — If CI/CD fails

```bash
gh run view <run-id> --log-failed --repo Pilgrim-Consulting-Group-LLC/dashboard-frontend
```

| Failure | Cause | Fix |
|---|---|---|
| `ng build` errors | TypeScript / template errors in Angular source | Fix locally, commit, push to `pilgrim` |
| Bundle budget exceeded | Component styles over limit | Increase `maximumWarning` in `angular.json` (k8s config) |
| `AADSTS700213` OIDC error | Federated credential missing for this branch | Check `az ad app federated-credential list --id a14056ed-019f-4ab1-9290-ef59e1c1c8ab` |
| `CrashLoopBackOff` after deploy | nginx config issue or bad dist output path | Check `kubectl logs -n dashboard-frontend <pod> --previous` |
| Pod probe failing | `/healthz` not responding | Verify `nginx.conf` has the `/healthz` location block |
| TLS `False` | cert-manager not yet issued | Wait 2-3 min; check `kubectl get challenges -A` |

---

### Step 8 — Config changes (appconfig.k8s.json)

If the API URL or base URL needs changing:

```bash
cd /Users/kennpalm/source/th/ai-reporting-framework-angular
# Edit src/assets/appconfig.k8s.json
# remoteServiceBaseUrl — the backend API (dash-api.studiocommander.info)
# appBaseUrl — this frontend's own URL (dash.studiocommander.info)
git add src/assets/appconfig.k8s.json
git commit -m "config: update k8s API/app URLs"
git push pilgrim HEAD:release
```

---

### Step 9 — Rollback

```bash
helm history dashboard-frontend -n dashboard-frontend
helm rollback dashboard-frontend <revision> -n dashboard-frontend
kubectl rollout status deployment/dashboard-frontend -n dashboard-frontend
```
