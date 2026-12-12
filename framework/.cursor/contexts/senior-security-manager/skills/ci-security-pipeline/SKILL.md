# Skill: CI Security Pipeline

> **Layer:** 8figure  
> Review and manage the CI security job suite: TruffleHog secrets scanning, OSV-Scanner dependency check, and CodeQL deep taint analysis. Covers calibration mode, triage, promotion to blocking, and GHAS Security tab interpretation.

---

## 1. Overview

The 8figure CI security pipeline is defined in `.github/workflows/security-ci.yml` (TruffleHog + OSV-Scanner) and `.github/workflows/codeql.yml` (CodeQL). All jobs start in **calibration mode** (`continue-on-error: true` or weekly-only schedule) per DEC-SDT-009 and DEC-SDT-010. Each tool is promoted to blocking after a triage report is approved by the Security Manager and PM.

---

## 2. Activation phrases

- "review CI security jobs"
- "triage TruffleHog CI finding"
- "promote CodeQL to blocking"
- "calibrate CI security"
- "review CodeQL results"
- "TruffleHog fired in CI"
- "OSV scanner CI finding"
- "CodeQL alert in Security tab"

---

## 3. TruffleHog (`trufflehog-scan` job)

### 3a. What it does

Scans the commit range (`base..HEAD`) for verified secrets using `trufflesecurity/trufflehog@v3`. Uses `--verified --only-verified` — only reports secrets that TruffleHog can verify are active credentials via the issuer's API. This greatly reduces false positives compared to unverified scanning.

### 3b. Current state

- **Action pin:** `trufflesecurity/trufflehog@v3` (per DEC-SDT-010, never `@main`)
- **Calibration mode:** `continue-on-error: true` — findings are reported but do not block PRs
- **Schedule:** runs on push/PR to main and weekly (Monday 03:00 UTC)

### 3c. Triaging a TruffleHog finding

| Finding type | Gitleaks also found it? | Action |
|---|---|---|
| Verified active credential | Yes (new secret slipped through) | **Immediately revoke + rotate.** Remove from codebase history. Push a clean commit. |
| Verified active credential | No (Gitleaks missed it) | Revoke + rotate. Add a Gitleaks rule to `.gitleaks.toml` to catch the same pattern at commit time. |
| Unverified / false positive | — | Add pattern to `.gitleaks.toml` allowlist if it also triggers Gitleaks. Check if TruffleHog supports ignoring the specific rule. |

TruffleHog findings appear in:
1. The GitHub Actions job log for the `trufflehog-scan` step
2. The GitHub Security tab (SARIF upload via `security-events: write` permission, GHAS required)

### 3d. Promoting TruffleHog to blocking

1. Review 2 weeks of TruffleHog CI run logs. Confirm all findings are either resolved or documented false positives.
2. File a triage report at `docs/security/trufflehog-triage-sprint-1.md`.
3. PM approves the triage report.
4. Edit `.github/workflows/security-ci.yml` — remove `continue-on-error: true` from `trufflehog-scan`.
5. Merge the change. TruffleHog is now a blocking PR gate.

---

## 4. OSV-Scanner (`osv-scan` job)

### 4a. What it does

Runs `osv-scanner --lockfile src/pnpm-lock.yaml` on every push/PR. Scans against the OSV (Open Source Vulnerabilities) database. Reports vulnerabilities in direct and transitive dependencies.

### 4b. Current state

- **Calibration mode:** `continue-on-error: true` — findings do not block PRs
- Reason: **61 pre-existing vulnerabilities** in `src/pnpm-lock.yaml` (S-01 discovery). Until these are resolved, OSV-Scanner CI would block every PR.

### 4c. Triaging OSV CI findings

1. `osv-scanner --lockfile src/pnpm-lock.yaml` — run locally to get the full report
2. Cross-reference with GitHub Security → Dependabot alerts (same vulnerability database)
3. Prioritise by CVSS score:
   - **Critical (≥ 9.0):** must fix before next sprint closes
   - **High (7.0–8.9):** plan a fix WU for the current or next sprint
   - **Medium/Low:** add to dependency-update sprint backlog

### 4d. Promoting OSV-Scanner to blocking

1. Resolve all Critical + High vulnerabilities in `src/pnpm-lock.yaml`
2. Confirm `osv-scanner --lockfile src/pnpm-lock.yaml` exits 0 locally
3. Edit `.github/workflows/security-ci.yml` — remove `continue-on-error: true` from `osv-scan`
4. Remove the `|| echo` advisory fallback from `src/package.json` `lint-staged`
5. File a completion report. PM approves.

---

## 5. CodeQL (`analyze` job in `codeql.yml`)

### 5a. What it does

Runs GitHub's CodeQL deep taint analysis using the `security-extended` query suite. Detects complex vulnerability patterns including SQL injection, XSS, path traversal, SSRF, and insecure deserialization across the TypeScript codebase.

Results upload to GitHub's Security tab (GHAS required — confirmed available per DEC-SDT-006).

### 5b. Current state

- **Schedule:** weekly, Monday 02:00 UTC + `workflow_dispatch` for manual runs
- **Push/PR triggers:** commented out pending DEC-SDT-009 calibration approval
- **Query suite:** `security-extended` (broader than the default `security-and-quality`)
- **Build:** `pnpm build` runs with `continue-on-error: true` (JS/TS CodeQL does not require a successful build)

### 5c. Interpreting CodeQL Security tab findings

After the first weekly run, findings appear in:
`GitHub repository → Security → Code scanning alerts`

Each alert shows:
- **Rule ID** — e.g., `js/sql-injection`, `js/xss`, `js/path-injection`
- **Severity** — Critical / High / Medium / Low / Note
- **Location** — file + line range + code snippet
- **Taint path** — the data flow from source (user input) to sink (dangerous operation)

### 5d. CodeQL triage process (DEC-SDT-009)

1. **Within 2 weeks of M-03 close**, Security Manager reviews all CodeQL alerts
2. For each alert, classify as one of:
   - `confirmed_vulnerability` — real, exploitable issue → create a WU immediately
   - `false_positive` — CodeQL is wrong → dismiss alert with justification in GitHub Security tab
   - `won't_fix` — theoretical risk, no realistic exploit path → dismiss with justification
   - `defer` — valid but low priority → track in security backlog
3. File the triage report at `docs/security/codeql-triage-sprint-1.md`
4. PM reviews and approves the report

### 5e. Promoting CodeQL to PR-blocking

After the triage report is approved:
1. Edit `.github/workflows/codeql.yml` — uncomment push/PR triggers:
   ```yaml
   push:
     branches: [main]
     paths:
       - 'src/server/routers/**'
       - 'src/server/auth/**'
   pull_request:
     paths:
       - 'src/server/routers/**'
       - 'src/server/auth/**'
   ```
2. Create a corresponding GitHub branch protection rule (or GHAS code scanning required check)
3. This is tracked as WU-CodeQL-Promote (post-project, after triage window)

---

## 6. Viewing CI security results

| Tool | Where results appear |
|---|---|
| TruffleHog | GitHub Actions job log → `TruffleHog — secrets scan` step + GHAS Security tab |
| OSV-Scanner | GitHub Actions job log → `Scan lockfile` step |
| CodeQL | GitHub Security → Code scanning alerts |
| All tools | GitHub Security → Overview dashboard |

---

## 7. Non-negotiables

- **Never remove `continue-on-error: true` without a triage report approved by PM.** The calibration window exists to prevent alert fatigue before the team is prepared to act on findings.
- **TruffleHog pin MUST stay `@v3`.** Never use `@main` (DEC-SDT-010). Pin changes require a Security Manager review.
- **CodeQL push/PR triggers remain commented out until DEC-SDT-009 triage is complete.** Enabling them prematurely will fail every PR if CodeQL finds pre-existing issues.
- **GHAS is required** for Security tab uploads. If GHAS is revoked, the `security-events: write` permission grants will fail silently — monitor the Actions run logs.

---

## See also

- `.github/workflows/security-ci.yml` — TruffleHog + OSV CI jobs
- `.github/workflows/codeql.yml` — CodeQL workflow
- `docs/security/codeql-triage-sprint-1.md` — (to be created after first weekly run)
- [`../pre-commit-security-review/SKILL.md`](../pre-commit-security-review/SKILL.md) — pre-commit layer
- [`../supply-chain-audit/SKILL.md`](../supply-chain-audit/SKILL.md) — CVE triage and Socket.dev
- WU-09, WU-10, WU-11 completion reports (S-02)
