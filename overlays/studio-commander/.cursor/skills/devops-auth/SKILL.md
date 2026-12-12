# Skill: devops-auth

## Purpose

Verify and establish authentication to Azure, GitHub, and AKS before any platform operation.

## When to use

Run this skill at the start of **every DevOps session** or whenever a subsequent command returns an auth error. Also run when the user says "log in", "authenticate", "am I connected", or "check my credentials".

---

## Steps

### Step 1 — Azure CLI

```bash
az account show --query "{name:name, sub:id}" -o table
```

**Expected:** `Azure subscription 1` / `afe87ea2-aa50-4b97-ae5a-341f3e4b8df8`

If wrong or not logged in:
```bash
az login
az account set --subscription afe87ea2-aa50-4b97-ae5a-341f3e4b8df8
az account show --query "{name:name, sub:id}" -o table   # verify
```

---

### Step 2 — GitHub CLI

```bash
gh auth status
```

**Expected:** `Logged in to github.com account intrust`

If not authenticated:
```bash
gh auth login
# Choose: GitHub.com → HTTPS → browser
```

---

### Step 3 — kubectl (AKS)

```bash
kubectl cluster-info 2>/dev/null | head -2
```

If no cluster or wrong cluster:
```bash
az aks get-credentials \
  --resource-group rg-sc-staging \
  --name aks-sc-staging \
  --overwrite-existing
kubectl get nodes   # verify
```

---

### Step 4 — Report

After all three checks, report to the user:

```
Azure  : ✓ Azure subscription 1 (afe87ea2...)
GitHub : ✓ intrust
kubectl: ✓ aks-sc-staging (N nodes ready)
```

If any check failed, report the failure and the fix applied.
