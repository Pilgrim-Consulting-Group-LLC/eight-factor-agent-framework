# Skill: devops-deploy-frontend

## Purpose

Deploy or redeploy the Studio Commander Angular SPA to `staging.studiocommander.app`.

## When to use

When the user says "deploy the frontend", "push the frontend", "release the frontend", or after merging into the `release` branch and wanting to trigger CI/CD.

---

## Application Facts (from platform-system-map.md)

| Property | Value |
|---|---|
| Local repo | `/Users/kennpalm/source/tigerrock` |
| Primary remote | `origin` → Bitbucket (`thegrowthteam/tigerrock`) |
| Deploy remote | `github` → `https://github.com/intrust/new-day.git` |
| Trigger branch | `release` (push to `github` remote) |
| K8s namespace | `studiocommander-staging` |
| Helm release | `studiocommander-staging` |
| URL | `https://staging.studiocommander.app` |

---

## Steps

### Step 1 — Auth check

Run `devops-auth` skill or verify manually:
```bash
az account show --query name -o tsv   # must be "Azure subscription 1"
gh auth status                         # must be "intrust"
```

---

### Step 2 — Check current branch and status

```bash
cd /Users/kennpalm/source/tigerrock
git status
git log --oneline -5
git branch
```

Confirm you are on `release` (or the branch to deploy from) and it is clean / up-to-date.

---

### Step 3 — Push to GitHub to trigger CI/CD

```bash
cd /Users/kennpalm/source/tigerrock
git push github release   # triggers deploy-staging-release.yml
```

If a force-redeploy is needed without new code:
```bash
git commit --allow-empty -m "Force redeploy [skip ci: false]"
git push github release
```

---

### Step 4 — Monitor CI/CD run

```bash
sleep 10
gh run list --repo intrust/new-day --limit 3

# Watch live
gh run watch --repo intrust/new-day
```

---

### Step 5 — Verify deployment

```bash
kubectl rollout status deployment \
  -n studiocommander-staging \
  --timeout=5m

curl -sk -o /dev/null -w "Frontend HTTP: %{http_code}\n" \
  https://staging.studiocommander.app/
```

**Expected:** `HTTP 200`

---

### Step 6 — If CI/CD fails

1. Check logs: `gh run view <run-id> --log-failed --repo intrust/new-day`
2. Common causes:
   - Bundle budget exceeded → increase `maximumWarning`/`maximumError` in `angular.json`
   - TypeScript errors → fix locally, commit, push
   - OIDC auth failure → verify federated credential for `release` branch exists
3. Fix, commit to `release`, push to `github` remote.
