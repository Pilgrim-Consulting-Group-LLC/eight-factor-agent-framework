# Skill: Supply Chain Audit

> **Layer:** 8figure  
> Investigate Socket.dev supply-chain alerts, triage CVEs from OSV/Dependabot, and manage the dependency security backlog. Covers Socket.dev alert interpretation, the R-06 fallback, and the 61-vulnerability upgrade backlog from Sprint S-01.

---

## 1. Overview

8figure's supply chain security posture uses a layered approach:

1. **Socket.dev GitHub App** (primary) — detects malicious package behaviour (typosquats, install-script additions, maintainer changes, obfuscated code) on PRs touching `package.json` or `pnpm-lock.yaml`
2. **OSV-Scanner** (secondary) — CVE-database scan of the lockfile, runs pre-commit (advisory) and in CI (calibration mode)
3. **GitHub Dependabot** (R-06 fallback) — version update PRs and vulnerability alerts, activated if Socket.dev is unavailable

---

## 2. Activation phrases

- "investigate Socket.dev finding"
- "triage CVE"
- "review dependency risk"
- "supply chain audit"
- "review socket alert"
- "SocketSecurity bot commented on my PR"
- "new vulnerability in pnpm-lock.yaml"
- "Dependabot alert"
- "review OSV vulnerability"

---

## 3. Socket.dev — Alert interpretation

### 3a. When Socket.dev fires

After the Socket.dev GitHub App is installed (AC-24b), a **Socket Security** check appears on PRs that touch `package.json` or `src/pnpm-lock.yaml`. The `@SocketSecurity` bot posts a PR comment explaining each alert.

### 3b. Alert type reference

| Alert Type | Risk Level | What it means | Action |
|---|---|---|---|
| `new-author` | Low / Info | A new maintainer uploaded this package version | Review the new maintainer's history. If suspicious, hold the PR. |
| `install-script` | High | Package added a `postinstall`/`preinstall` script in a newer version | **Inspect the script.** If it executes shell commands or downloads content, treat as Critical. Reject the version bump until the script is reviewed and justified. |
| `obfuscated-code` | Critical | Minified or obfuscated code added to the package that is not in its source repo | **Do not merge.** Pin to the last safe version immediately. File a security incident report. |
| `typosquat` | Critical | Package name is suspiciously similar to a popular package | **Do not install.** Remove from `package.json`. Check if the typo was already in lockfile (means someone already installed it). |
| `protestware` | Critical | Package intentionally corrupts data or exfiltrates env vars | **Do not merge. Pin to last safe version. Consider replacing the package entirely.** |
| `dependency-confusion` | Critical | Public package name shadows a private/internal package name | Remove the package. Investigate if it was installed in any environment. |
| `maintainer-change` | Medium | Package ownership transferred to a new entity | Check the new maintainer's reputation. Consider pinning the current version until the transfer is understood. |
| `funding-package-installed` | Info | Package has a funding mechanism | No action required unless other signals are present. |

### 3c. Responding to a Socket.dev alert

1. Click the alert link in the `@SocketSecurity` PR comment
2. Review the Package Health page on socket.dev for the affected package
3. Check the package changelog and release notes for the flagged version
4. If alert is a false positive or acceptable risk: click **"Ignore"** on the Socket.dev PR check with a justification. This is logged.
5. If alert is a real threat: reject the PR until the dependency is pinned to a safe version or replaced

---

## 4. R-06 Fallback: Socket.dev unavailable

If the Socket.dev GitHub App could not be installed within 24 hours of S-02 sprint open (per AC-24b), the R-06 fallback applies:

### 4a. Dependabot version updates (`.github/dependabot.yml`)

```yaml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/src"
    schedule:
      interval: "weekly"
    open-pull-requests-limit: 5
```

This generates automated PRs to upgrade outdated dependencies. Review each PR's OSV-Scanner CI result before merging.

### 4b. GitHub Dependency Review Action (`.github/workflows/dependency-review.yml`)

```yaml
name: Dependency Review
on: [pull_request]
jobs:
  dependency-review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/dependency-review-action@v4
        with:
          fail-on-severity: high
```

This blocks PRs that introduce High or Critical CVEs in dependency changes.

---

## 5. OSV-Scanner CVE triage

### 5a. The 61-vulnerability backlog (S-01 discovery)

As of Sprint S-01 (2026-04-26), `src/pnpm-lock.yaml` has **61 known vulnerabilities** across 59 packages. Reported via both OSV-Scanner and GitHub Security → Dependabot.

**Priority upgrades (High/Critical first):**

| Package | Current | Target | CVSS | Action |
|---|---|---|---|---|
| `@trpc/server` | current | `11.8.0` | 8.5 (High) | Upgrade in dependency-update sprint |
| `drizzle-orm` | current | `0.45.2` | 7.5 (High) | Upgrade in dependency-update sprint |
| Others | — | — | Medium/Low | Batch-upgrade in dependency-update sprint |

### 5b. CVE triage process

For each OSV finding:

1. **Identify the package and vulnerability ID** (e.g., `GHSA-xxxx-xxxx-xxxx`)
2. **Assess exploitability:** Is the vulnerable code path reachable in 8figure? (e.g., if only a server-side utility is affected and we never call the vulnerable function with attacker input, risk is lower)
3. **Check for a fix:** `osv-scanner --lockfile src/pnpm-lock.yaml` output lists the minimum safe version
4. **Upgrade:** Edit `src/package.json`, run `pnpm install`, verify with `pnpm check` + `pnpm test`
5. **Document:** Add an entry to `docs/security/dependency-upgrade-log.md` with the CVE ID, affected package, before/after version, and exploitability assessment

### 5c. Batching upgrades

Avoid upgrading all dependencies at once — this risks introducing breaking changes. Instead:
1. Create a dedicated `dependency-update` sprint (or sub-sprint)
2. Upgrade in groups: patch-level first, then minor, then major
3. Run `pnpm check` + `pnpm test` after each group
4. Run `osv-scanner --lockfile src/pnpm-lock.yaml` after each group to verify CVE count decreases

---

## 6. Escalation path

| Severity | Timeline | Escalation |
|---|---|---|
| Critical (supply chain attack or CVSS ≥ 9.0) | Immediate (same day) | Security Manager → PM → Engineering halt. File incident report. |
| High (CVSS 7.0–8.9) | Current or next sprint | Security Manager creates a WU. PM prioritises. |
| Medium | Next dependency-update sprint | Add to security backlog. |
| Low / Info | Quarterly review | Batch with major dependency update. |

---

## 7. Non-negotiables

- **Never bypass Socket.dev alerts by clicking "Ignore" without a written justification.** The rationale must be recorded in the Socket.dev dashboard and in the PR description.
- **`install-script` alerts must be manually reviewed** before the PR is merged, regardless of the maintainer's reputation. Never auto-approve install-script additions.
- **Critical supply-chain findings halt the sprint.** No new features merge until the finding is resolved or explicitly accepted as residual risk with Security Manager sign-off.
- **The 61-vulnerability backlog is a tracked risk (R-12 in the risk register).** Do not add new vulnerable packages before this backlog is addressed.

---

## See also

- `docs/security/socket-dev-setup.md` — Socket.dev install guide + R-06 fallback
- `.github/workflows/security-ci.yml` — OSV-Scanner CI job
- [`../pre-commit-security-review/SKILL.md`](../pre-commit-security-review/SKILL.md) — OSV pre-commit advisory layer
- [`../ci-security-pipeline/SKILL.md`](../ci-security-pipeline/SKILL.md) — OSV CI calibration + Dependabot
- WU-05, WU-13 completion reports (S-01, S-02)
- `docs/features/security-dynamic-testing/risk-management-plan.md` → R-06, R-12
