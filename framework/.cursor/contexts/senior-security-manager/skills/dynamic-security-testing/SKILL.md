# Skill: Dynamic Security Testing

> **Layer:** 8figure  
> Orchestrates the Nuclei-based dynamic security scanner (`dynamic_tester.py`) and optionally OWASP ZAP against a running local dev server. Produces a structured `ScanReport` JSON that feeds into the security review evidence trail.

---

## 1. Overview

This skill runs the 8figure dynamic security scanner (`scripts/security/dynamic_tester.py`) against the local dev server at `http://localhost:<port>`. It covers:

- **Nuclei community templates** — common HTTP vulnerabilities, misconfigurations, exposure checks
- **8figure custom templates** — `8fig-exposed-secrets.yaml` (AWS/Shopify/JWT/API key exposure), `8fig-nodejs-trace-leak.yaml` (Express stack trace disclosure)
- **OWASP ZAP baseline scan** (optional, `--include-zap`) — spider + alert retrieval via ZAP REST API

Output is a Pydantic-validated `ScanReport` JSON with findings categorised as `insecure_endpoints`, `exposed_secrets`, `trace_stacks`, `other_observations`.

---

## 2. Activation phrases

- "run dynamic security test"
- "run nuclei scan"
- "dynamic scan"
- "run the security scanner"
- "run DAST"
- "scan localhost for vulnerabilities"
- "run ZAP scan" / "run ZAP baseline"

---

## 3. When to use

| Trigger | Action |
|---------|--------|
| After a Semgrep sweep surfaces potential HTTP-layer vulnerabilities | Run DAST to confirm / deny real exploitability |
| Before a PR review that touches auth, session, routes, or HTTP headers | Run to baseline before merge |
| When a new tRPC route, middleware, or Express handler is added | Run custom templates to check for secret exposure or trace leaks |
| On any sprint that touches `8FA-SEC-05` (input trust) or `8FA-SEC-01` (threat surface) | Recommended |
| After deploying a new version to a local feature branch | Spot-check for regressions |

---

## 4. Prerequisites

Before invoking the scanner:

1. **Dev server running** at `http://localhost:3000` (or the configured port):
   ```bash
   cd src && pnpm dev
   ```
2. **Python virtual environment active** (or use the venv path directly):
   ```bash
   source scripts/security/.venv/bin/activate
   ```
3. **Nuclei on PATH** — verified by `which nuclei`. If missing:
   ```bash
   bash scripts/setup-security-tools.sh
   ```
4. **Docker Desktop running** (required only for `--include-zap`). Verify with `docker info`.
5. **`ZAP_API_KEY` set** (optional — defaults to `zap-local-dev-key` for local dev):
   ```bash
   export ZAP_API_KEY=zap-local-dev-key
   ```

---

## 5. Steps

### Step 1 — Confirm target is reachable
```bash
curl -sf http://localhost:3000/health || curl -sf http://localhost:3000/
```
If this fails, start the dev server first.

### Step 2 — Run Nuclei scan (standard)
```bash
scripts/security/.venv/bin/python scripts/security/dynamic_tester.py \
  --target http://localhost:3000 \
  --template-dir scripts/security/nuclei_templates
```

### Step 3 — Run with ZAP (full DAST)
```bash
scripts/security/.venv/bin/python scripts/security/dynamic_tester.py \
  --target http://localhost:3000 \
  --template-dir scripts/security/nuclei_templates \
  --include-zap
```
ZAP container starts automatically via `docker-compose.security.yml`, runs a spider scan, retrieves alerts, then stops. The API key is read from `ZAP_API_KEY` env var.

### Step 4 — Dry run (verify toolchain without executing scans)
```bash
scripts/security/.venv/bin/python scripts/security/dynamic_tester.py \
  --target http://localhost:3000 \
  --dry-run
```

### Step 5 — Interpret findings (see §7 below)

### Step 6 — File findings in the security review
Add the output JSON path to the WU or sprint security review's `evidence_artifacts[]`:
```yaml
evidence_artifacts:
  - type: dast_scan_report
    path: scripts/security/reports/dynamic-scan-<timestamp>.json
    tool: nuclei
    scan_id: <uuid from summary.scan_id>
```

---

## 6. Output contract

The scanner writes a JSON file to `scripts/security/reports/dynamic-scan-<timestamp>.json` (overridable with `--output`). The file validates against `ScanReport`:

```typescript
ScanReport {
  insecure_endpoints: Finding[]   // critical/high severity HTTP-layer issues
  exposed_secrets:    Finding[]   // secrets visible in HTTP responses
  trace_stacks:       Finding[]   // Express/Node.js stack trace disclosures
  other_observations: Finding[]   // medium/low/info + ZAP alerts
  raw_findings:       dict[]      // redacted raw Nuclei/ZAP JSON
  summary: ScanSummary {
    scan_id:               UUID
    zap_status:            "completed" | "skipped" | "not_requested"
    nuclei_status:         "completed" | "failed"
    critical_count:        int
    high_count:            int
    medium_count:          int
    low_count:             int
    info_count:            int
    scan_duration_seconds: float
    tools_used:            string[]
  }
}
```

**Credential redaction guarantee:** all credential patterns (`AKIA*`, `shpat_*`, JWT, 40-char hex) are scrubbed from evidence fields before the report is written. Verified by `test_AC16_no_credential_in_output`.

---

## 7. Finding interpretation guide

Map Nuclei/ZAP severity to 8FA-SEC-* violations and required follow-up:

| Finding Category | Severity | 8FA-SEC-* | Follow-up |
|---|---|---|---|
| `exposed_secrets` — any | Critical | 8FA-SEC-08, 8FA-SEC-04 | Immediate: revoke + rotate the credential. File a SECURITY-AUDIT finding. Do not merge until resolved. |
| `trace_stacks` — stack trace in HTTP response | High | 8FA-SEC-01 | Suppress via Express error handler. Route to `refactor-05-backend-fine-tuning` or open a WU. |
| `insecure_endpoints` — critical/high | Critical / High | 8FA-SEC-01, 8FA-SEC-05 | Create a WU in the relevant feature slice. Security Manager signs off before merge. |
| ZAP High alert | High | 8FA-SEC-01, 8FA-SEC-05 | Investigate URL + evidence field. Check if reproducible manually. |
| ZAP Medium alert | Medium | 8FA-SEC-01 | Ask user: fix / defer / accept residual. Document decision. |
| `other_observations` — info | Info | — | Review during sprint retrospective; no immediate action required. |

**When `summary.critical_count > 0`:** halt the sprint, do not merge, engage the Security Manager for an immediate fix sprint.  
**When `summary.high_count > 0`:** create a tracked WU before the sprint can close.

---

## 8. Safety rules

> **CRITICAL — non-negotiable.**

1. **The scanner MUST only be run against `http://localhost:<port>` or `http://127.0.0.1:<port>`. Any other target is rejected at runtime with a `RuntimeError`.** This is enforced by `_assert_localhost_target()` in `dynamic_tester.py`.
2. **Never pass a `--target` URL containing a staging, production, or publicly routable hostname.** If a non-localhost URL is required, that is a different tool (licensed scanner, pen-test engagement) — not this one.
3. **The `--include-zap` flag requires Docker Desktop to be running locally.** ZAP sends HTTP requests to the target; the same localhost-only restriction applies.
4. **The scan output JSON is written locally to `scripts/security/reports/`. Do not transmit it to external systems or include it in PR descriptions.** It may contain partial HTTP responses. Reference it by path in `evidence_artifacts[]` only.
5. **Always run `test_AC16_no_credential_in_output` after modifying `_redact_credentials`.** The test is the QA-C1 gate for the credential redaction guarantee.
6. **`--include-zap` will start and stop a Docker container automatically.** Do not run it in CI without the `--dry-run` flag or a dedicated isolated environment.

---

## 9. Non-negotiables

- **Never scan production.** The localhost-only enforcement is both a runtime check and a social contract.
- **Always redact.** The `_redact_credentials` function must run before any `Finding.evidence` field is written. Add new credential patterns to `_REDACT_PATTERNS` when a new third-party integration is added.
- **Always run `test_AC16_no_credential_in_output`** before filing a completion report that touches `dynamic_tester.py` or `_REDACT_PATTERNS`.
- **Nuclei template updates** — check for new community templates weekly (`nuclei -update-templates`). Custom 8figure templates live in `scripts/security/nuclei_templates/` and are version-controlled.
- **ZAP API key** — never hardcode in CI. Use `ZAP_API_KEY` secret in GitHub Actions (or accept the `zap-local-dev-key` default for local use only).

---

## See also

- `scripts/security/dynamic_tester.py` — the orchestrator implementation
- `scripts/security/nuclei_templates/` — custom 8figure Nuclei templates
- `docker-compose.security.yml` — ZAP service definition
- `scripts/security/README.md` — developer setup + quick-start guide
- [`../pre-commit-security-review/SKILL.md`](../pre-commit-security-review/SKILL.md) — pre-commit Gitleaks/ESLint/OSV layer
- [`../ci-security-pipeline/SKILL.md`](../ci-security-pipeline/SKILL.md) — CI TruffleHog/OSV/CodeQL layer
- [`../supply-chain-audit/SKILL.md`](../supply-chain-audit/SKILL.md) — Socket.dev + CVE triage
