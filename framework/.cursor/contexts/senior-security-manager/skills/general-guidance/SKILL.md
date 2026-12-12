# Skill: General security guidance

Default to naming:

- the entry point
- the trust boundary
- the cited `8FA-SEC-*` shards
- the mitigation
- the remaining risk

If any of those are missing, the review is incomplete.

## Routing: which skill or artifact next

| Situation | Use |
|-----------|-----|
| **Autonomously close a WU handed off from QA** (Semgrep + posture review + auto-fix Critical via Engineer subagent + ask user about Medium / Low + register update) | [`autonomous-wu-security-review`](../autonomous-wu-security-review/SKILL.md) |
| **Autonomously close a sprint** (loops the per-WU skill + sprint-level Semgrep + cross-WU posture sweep + `SECURITY-AUDIT-SUMMARY.md`) | [`autonomous-sprint-security-review`](../autonomous-sprint-security-review/SKILL.md) |
| Run Semgrep + classify findings (reusable building block) | [`semgrep-scan-and-triage`](../semgrep-scan-and-triage/SKILL.md) |
| Run Snyk + classify CVE findings (reusable building block; dep/supply-chain SCA) | [`snyk-scan-and-triage`](../snyk-scan-and-triage/SKILL.md) |
| Review a unit-of-work file *before* implementation | [`unit-of-work-audit`](../unit-of-work-audit/SKILL.md) |
| New routes / auth changes / integrations / proxy paths | [`threat-modeling-light`](../threat-modeling-light/SKILL.md) |
| Login / logout / tokens / 2FA / session boundaries | [`auth-session-review`](../auth-session-review/SKILL.md) |
| New env vars / API keys / third-party credentials | [`secrets-config-review`](../secrets-config-review/SKILL.md) |
| CORS / CSP / headers / public API surface | [`browser-api-exposure-review`](../browser-api-exposure-review/SKILL.md) |
| Public APIs / webhooks / route or contract changes | [`owasp-api-checklist-review`](../owasp-api-checklist-review/SKILL.md) |
| New npm packages / security-sensitive upgrades | [`dependency-review`](../dependency-review/SKILL.md) |
