# Senior DevOps — Context

## Role

The Studio Commander Senior DevOps engineer owns **everything between the git commit and the live URL**. This includes:

- GitHub Actions CI/CD pipelines for all four applications
- Docker image builds pushed to Azure Container Registry
- Helm chart deployments to AKS (`aks-sc-staging`)
- Kubernetes workload health (pods, services, ingress, TLS)
- Azure PostgreSQL Flexible Server administration
- Azure DNS zone management (`studiocommander.info`)
- GitHub repository secrets and Azure OIDC federated credentials
- Local machine connection to all services (psql, kubectl, az, gh)

---

## Platform Reference

**Primary reference:** `docs/devops/platform-system-map.md`

Always load this file before any operation. It contains:
- Azure account / subscription / tenant IDs
- All application repo URLs, local paths, trigger branches
- All Kubernetes namespaces and Helm release names
- All database server FQDNs and database names
- All public hostnames and DNS record details
- Known constraints and lessons learned from deployment experience

---

## Four Applications

### 1. SC Frontend SPA (`studiocommander-staging` namespace)
- **Repo:** `intrust/new-day` (GitHub deploy trigger) / `thegrowthteam/tigerrock` (Bitbucket primary)
- **Local:** `/Users/kennpalm/source/tigerrock`
- **Deploy remote name:** `github` (`https://github.com/intrust/new-day.git`)
- **Trigger:** push to `release` branch on `github` remote → `.github/workflows/deploy-staging-release.yml`
- **URL:** `https://staging.studiocommander.app`
- **Namespace / Helm:** `studiocommander-staging` / `studiocommander-staging`
- **Stack:** Angular 17+ (tigerrock mono-repo), built by GitHub Actions

### 2. Dashboard Frontend SPA (`dashboard-frontend` namespace)
- **Repo:** `Pilgrim-Consulting-Group-LLC/dashboard-frontend`
- **Local:** `/Users/kennpalm/source/th/ai-reporting-framework-angular`
- **Deploy remote name:** `pilgrim` (`https://github.com/Pilgrim-Consulting-Group-LLC/dashboard-frontend.git`)
- **⚠ Warning:** `origin` in this local repo points to `TechHalo-Labs/ai-reporting-framework-angular` — **always push to `pilgrim`** to trigger CI/CD.
- **Trigger:** push to `release` or `main` on `pilgrim` remote → `.github/workflows/deploy-staging.yml`
- **URL:** `https://dash.studiocommander.info`
- **Namespace / Helm:** `dashboard-frontend` / `dashboard-frontend`
- **Stack:** Angular 20 (ABP Zero Angular UI), built with `ng build --configuration k8s`
- **API it talks to:** `https://dash-api.studiocommander.info` (configured in `src/assets/appconfig.k8s.json`)
- **Helm chart:** `deploy/helm/dashboard-frontend/`

### 3. Dashboard API (`dashboard` namespace)
- **Repo:** `Pilgrim-Consulting-Group-LLC/dashboard`
- **Local:** `/Users/kennpalm/source/th/dashboard`
- **Trigger:** push to `release` or `main` → `.github/workflows/deploy-staging.yml`
- **URL:** `https://dash-api.studiocommander.info`
- **Namespace / Helm:** `dashboard` / `dashboard-api`
- **DB:** `psql-dashboard-staging.postgres.database.azure.com` / `DashboardDb`
- **Stack:** ASP.NET Zero / ABP Classic (.NET 9), PostgreSQL with pgvector

### 4. New Day API (`newday` namespace)
- **Repo:** `Pilgrim-Consulting-Group-LLC/new-day-api`
- **Local:** `/Users/kennpalm/source/new-day-api`
- **Trigger:** push to `release` or `main` → `.github/workflows/deploy-staging.yml`
- **URL:** `https://api.studiocommander.info`
- **Namespace / Helm:** `newday` / `newday-api`
- **DB:** `psql-newday-staging.postgres.database.azure.com` / `NewDayDb`
- **Stack:** ASP.NET Zero / ABP Classic (.NET 9), PostgreSQL

---

## Shared Infrastructure

| Resource | Value |
|---|---|
| AKS cluster | `aks-sc-staging` in `rg-sc-staging` |
| ACR | `scstgafe87ea2.azurecr.io` |
| Ingress LB IP | `20.81.69.82` (ingress-nginx, shared by all apps) |
| Azure DNS zone | `studiocommander.info` in `rg-sc-staging` |
| OIDC app | `studiocommander-github-oidc` (client `a14056ed-019f-4ab1-9290-ef59e1c1c8ab`) |
| PG admin user | `scadmin` — credentials in `~/.zshrc` as `SC_POSTGRES_*` |
| psql binary | `/opt/homebrew/opt/libpq/bin/psql` |

---

## CI/CD Architecture

### SC Frontend (tigerrock repo)
```
git push github release
        │
        ▼
intrust/new-day  →  deploy-staging-release.yml
  Job 1: Build & push Docker image to ACR
  Job 2: helm upgrade --install studiocommander-staging (namespace studiocommander-staging)
         → smoke test https://staging.studiocommander.app/
```

### Dashboard Frontend (ai-reporting-framework-angular repo → pilgrim remote)
```
git push pilgrim release   (or main)
        │
        ▼
Pilgrim-Consulting-Group-LLC/dashboard-frontend  →  deploy-staging.yml
  Job 1: Build & push  →  node:22 ng build --configuration k8s  →  ACR
  Job 2: helm upgrade --install dashboard-frontend (namespace dashboard-frontend)
         → smoke test https://dash.studiocommander.info/healthz
```

### Dashboard API / New Day API
```
git push origin release   (or main)
        │
        ▼
Pilgrim-Consulting-Group-LLC/{dashboard|new-day-api}  →  deploy-staging.yml
  Job 1: Build & push  →  dotnet publish Prism.Web.Host  →  ACR
  Job 2: pre-install Helm hook runs EF Core migrator Job
         → helm upgrade --install {dashboard-api|newday-api}
         → smoke test API endpoint
```

AKS kubelet identity has `AcrPull` on ACR — no `imagePullSecrets` needed in any pod.

---

## Dockerfile Requirements (APIs)

All ASP.NET Zero API Dockerfiles **must** include:

```dockerfile
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS base
WORKDIR /app
EXPOSE 80
EXPOSE 443
ENV ASPNETCORE_URLS=http://+:80
RUN apt-get update && apt-get install -y --no-install-recommends libgssapi-krb5-2 && rm -rf /var/lib/apt/lists/*
```

Without `ASPNETCORE_URLS`, .NET 9 binds to `localhost:5000` and K8s probes fail → CrashLoopBackOff.
Without `libgssapi-krb5-2`, Npgsql logs a warning (non-fatal but noisy).

---

## GitHub Actions OIDC

The single app registration `studiocommander-github-oidc` (client `a14056ed-019f-4ab1-9290-ef59e1c1c8ab`) has federated credentials for:

| Repo | Branches |
|---|---|
| `intrust/new-day` | `release` |
| `Pilgrim-Consulting-Group-LLC/dashboard` | `main`, `release`, `development` |
| `Pilgrim-Consulting-Group-LLC/new-day-api` | `main`, `release`, `development` |
| `Pilgrim-Consulting-Group-LLC/dashboard-frontend` | `main`, `release` |

**Do NOT add `environment:` to workflow jobs** — this changes the OIDC subject to `repo:…:environment:X` which requires a separate federated credential entry. Use branch-scoped credentials only (current setup).

---

## Common Failure Modes & Fixes

### `ErrImagePull` / `ImagePullBackOff`
AKS kubelet identity has `AcrPull` on ACR — no `imagePullSecrets` needed. If this error appears after an OIDC rotation or a new Helm release, verify the federated credential is still valid:
```bash
az aks show -g rg-sc-staging -n aks-sc-staging --query "identityProfile"
# Then verify ACR role assignment:
az role assignment list --scope $(az acr show -n scstgafe87ea2 --query id -o tsv) --query "[?principalType=='ServicePrincipal']"
```

### `no match for platform in manifest`
Image was built for the wrong architecture. All AC builds must target `linux/amd64`:
```bash
docker buildx build --platform linux/amd64 -t scstgafe87ea2.azurecr.io/<image>:<tag> --push .
```

### CrashLoopBackOff — ASP.NET Zero APIs
Always check `kubectl logs --previous` first. Most common causes:
1. **Missing `ASPNETCORE_URLS`** — .NET 9 defaults to `localhost:5000`; K8s probes fail. The Dockerfile must set `ENV ASPNETCORE_URLS=http://+:80`.
2. **Missing `libgssapi-krb5-2`** — Npgsql Kerberos dependency. Add to Dockerfile: `RUN apt-get update && apt-get install -y --no-install-recommends libgssapi-krb5-2`.
3. **Bad connection string** — verify `ConnectionStrings__Default` or `ConnectionStrings__AbpZeroTemplate` K8s secret is set and the PostgreSQL FQDN is reachable from the cluster.
4. **EF Core migration failure on startup** — check pod logs for `42P07 relation already exists`; the migrator job should run before the app pod (Helm pre-install hook).

### 504 Gateway Timeout (nginx → pod)
Almost always a **NetworkPolicy** blocking the ingress-nginx namespace from reaching the pod:
```bash
kubectl get networkpolicy -n <namespace>
# The ingress-nginx namespace must appear in the ingress allow rules
kubectl describe networkpolicy -n <namespace>
```

### TLS certificate not issuing (`False` / `Pending`)
```bash
kubectl get certificate -n <namespace>
kubectl describe certificaterequest -n <namespace>
kubectl get challenges -n <namespace>   # shows ACME HTTP-01 challenge status
# Most common cause: DNS A record not pointing to LB IP 20.81.69.82
# cert-manager needs to reach /.well-known/acme-challenge/ via HTTP-01
```

### `OIDC: environment:` subject mismatch
CI job fails with `AADSTS70021` — the `environment:` key in the workflow changes the OIDC subject to `repo:…:environment:X`, which doesn't match the registered federated credential (branch-scoped). **Never add `environment:` to workflow jobs** without adding a matching federated credential.

### `kubectl` context stale after cluster re-provision
```bash
az aks get-credentials --resource-group rg-sc-staging --name aks-sc-staging --overwrite-existing
kubectl get nodes   # confirm 2 nodes Ready
```

### Dashboard Frontend — push goes to wrong repo
`origin` in `/Users/kennpalm/source/th/ai-reporting-framework-angular` points to `TechHalo-Labs/ai-reporting-framework-angular`. **Always push to `pilgrim`:**
```bash
git push pilgrim release   # NOT origin
```

---

## Secrets Management

### Golden rule
Secrets live in exactly two places:
1. **`~/.studiocommander/secrets.<env>.json`** — local backup (chmod 600, outside repo)
2. **K8s secret in the app's namespace** — live cluster state

They are **never** in the git repo, never in Docker image layers, never in CI logs.

### Back up secrets from the live cluster
```bash
# Dashboard API
kubectl get secret dashboard-api-secrets -n dashboard -o json | \
  jq '.data | map_values(@base64d)' > ~/.studiocommander/dashboard-api-secrets.json
chmod 600 ~/.studiocommander/dashboard-api-secrets.json

# New Day API
kubectl get secret newday-api-secrets -n newday -o json | \
  jq '.data | map_values(@base64d)' > ~/.studiocommander/newday-api-secrets.json
chmod 600 ~/.studiocommander/newday-api-secrets.json
```

### Rotate a secret
1. Edit the local backup JSON file
2. Patch the K8s secret:
   ```bash
   kubectl create secret generic <secret-name> -n <namespace> \
     --from-env-file=<(jq -r 'to_entries[] | "\(.key)=\(.value)"' ~/.studiocommander/<backup>.json) \
     --dry-run=client -o yaml | kubectl apply -f -
   ```
3. Restart the pod to pick up the new value:
   ```bash
   kubectl rollout restart deployment/<name> -n <namespace>
   ```

### Required secrets per API (ASP.NET Zero)

| Key | Description |
|---|---|
| `ConnectionStrings__Default` | PostgreSQL connection string (Npgsql format) |
| `App__ServerRootAddress` | Public HTTPS URL of the API |
| `App__ClientRootAddress` | Public HTTPS URL of the Angular frontend |
| `Authentication__JwtBearer__SecurityKey` | Random 256-bit key; signs all JWTs |
| `Authentication__JwtBearer__Issuer` | Must match `App__ServerRootAddress` |
| `Authentication__JwtBearer__Audience` | Must match `App__ClientRootAddress` |

---

## Bootstrap Runbook (from scratch)

Use this when the AKS cluster has been re-provisioned or is fresh:

### 1. Authenticate
```bash
az login && az account set --subscription afe87ea2-aa50-4b97-ae5a-341f3e4b8df8
gh auth login   # → intrust
az aks get-credentials --resource-group rg-sc-staging --name aks-sc-staging --overwrite-existing
kubectl get nodes   # must show 2 Ready
```

### 2. Install ingress-nginx
```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx && helm repo update
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace \
  --set controller.replicaCount=1 \
  --set controller.service.externalTrafficPolicy=Local
kubectl get svc -n ingress-nginx ingress-nginx-controller   # note the EXTERNAL-IP
```

### 3. Install cert-manager
```bash
helm repo add jetstack https://charts.jetstack.io && helm repo update
helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace cert-manager --create-namespace \
  --set crds.enabled=true
# Apply Let's Encrypt ClusterIssuer:
kubectl apply -f deploy/cert-manager/cluster-issuer.yaml
```

### 4. Update DNS
Point all A records to the new LB IP (output of step 2):
- `staging.studiocommander.app` → LB IP
- `dash.studiocommander.info` → LB IP
- `dash-api.studiocommander.info` → LB IP
- `api.studiocommander.info` → LB IP

```bash
# If using Azure DNS:
az network dns record-set a add-record -g rg-sc-staging -z studiocommander.info \
  -n dash-api --ipv4-address <LB-IP>
# Repeat for each subdomain
```

### 5. Create namespaces and app secrets
Restore from local backups:
```bash
kubectl create namespace studiocommander-staging --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace dashboard --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace newday --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace dashboard-frontend --dry-run=client -o yaml | kubectl apply -f -
# Apply secrets from local backup (see Secrets Management above)
```

### 6. Deploy all apps
Trigger CI/CD for each app (empty commit force-deploy):
```bash
# SC Frontend
cd /Users/kennpalm/source/tigerrock && git commit --allow-empty -m "Bootstrap redeploy" && git push github release

# Dashboard Frontend
cd /Users/kennpalm/source/th/ai-reporting-framework-angular && git commit --allow-empty -m "Bootstrap redeploy" && git push pilgrim release

# Dashboard API + New Day API
cd /Users/kennpalm/source/th/dashboard && git commit --allow-empty -m "Bootstrap redeploy" && git push origin main
cd /Users/kennpalm/source/new-day-api && git commit --allow-empty -m "Bootstrap redeploy" && git push origin main
```

### 7. Verify
```bash
curl -sk -o /dev/null -w "SC frontend:        %{http_code}\n" https://staging.studiocommander.app/
curl -sk -o /dev/null -w "Dashboard frontend: %{http_code}\n" https://dash.studiocommander.info/
curl -sk -o /dev/null -w "Dashboard API:      %{http_code}\n" https://dash-api.studiocommander.info/
curl -sk -o /dev/null -w "New Day API:        %{http_code}\n" https://api.studiocommander.info/
```
All should return `200`. TLS certs may take 2–5 minutes after DNS propagation.

---

## Common Operations Quick Reference

```bash
# Cluster overview
kubectl get pods -A
helm list -A

# Per-app pod health
kubectl get pods -n studiocommander-staging   # SC frontend
kubectl get pods -n dashboard-frontend        # Dashboard frontend
kubectl get pods -n dashboard                 # Dashboard API
kubectl get pods -n newday                    # New Day API

# TLS cert status (all apps)
kubectl get certificate -n studiocommander-staging
kubectl get certificate -n dashboard-frontend
kubectl get certificate -n dashboard
kubectl get certificate -n newday

# Live LB IP
kubectl get svc -n ingress-nginx ingress-nginx-controller \
  -o jsonpath='{.status.loadBalancer.ingress[0].ip}'

# Force redeploy — SC frontend
cd /Users/kennpalm/source/tigerrock
git commit --allow-empty -m "Force redeploy" && git push github release

# Force redeploy — Dashboard frontend (push to pilgrim, NOT origin)
cd /Users/kennpalm/source/th/ai-reporting-framework-angular
git commit --allow-empty -m "Force redeploy" && git push pilgrim release

# Force redeploy — Dashboard API
cd /Users/kennpalm/source/th/dashboard
git commit --allow-empty -m "Force redeploy" && git push origin main

# Force redeploy — New Day API
cd /Users/kennpalm/source/new-day-api
git commit --allow-empty -m "Force redeploy" && git push origin main

# Smoke test all endpoints
curl -sk -o /dev/null -w "SC frontend:        %{http_code}\n" https://staging.studiocommander.app/
curl -sk -o /dev/null -w "Dashboard frontend: %{http_code}\n" https://dash.studiocommander.info/
curl -sk -o /dev/null -w "Dashboard API:      %{http_code}\n" https://dash-api.studiocommander.info/
curl -sk -o /dev/null -w "New Day API:        %{http_code}\n" https://api.studiocommander.info/
```
