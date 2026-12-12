# SEC-08 — Secrets management and environment handling

**Applies to:** API keys, cloud credentials, webhook secrets, session secrets, env files, config templates, and any work that changes how sensitive configuration is stored or loaded.
**Enforcement:** `peer-review` (security manager) + `automated:gitleaks|trufflehog|detect-secrets` pre-commit hook + CI step + `automated:semgrep` for hardcoded-credential patterns.
**Tier alignment:** required across all tiers; rotation cadence and emergency runbook are `tier: standard` and above.

## Rules

1. **Never commit real secrets to git.** Templates may describe key names, not live values.
2. New config values must be classified as one of: `safe-to-commit`, `environment-specific`, or `secret`.
3. Secret-bearing features must document **where the secret lives, who supplies it, and what the rotation / disable path is**.
4. Frontend-exposed runtime config must be treated as **public** unless proven otherwise.
5. Changes that **expand where a secret is used** must be reviewed like a new secret introduction, not a small refactor.

## Secret scanning in CI

1. **Pre-commit hook:** install a secret scanning tool (`gitleaks`, `trufflehog`, `detect-secrets`) as a pre-commit hook. The hook scans staged files for patterns matching API keys, tokens, passwords, and private keys.
2. **CI pipeline step:** add a secret scanning step on every PR. Catches secrets that bypass the local pre-commit hook.
3. **Baseline suppression:** when first enabling scanning, generate a baseline of known false positives. Review and update the baseline periodically.
4. **Failure is blocking.** A secret detection finding blocks the PR from merging. There are no exceptions — verify and either remove or add to the false-positive baseline with justification.

## Rotation cadence (recommended baseline)

| Secret type | Rotation frequency | Owner |
|-------------|-------------------|-------|
| Third-party API keys (payment, CRM, analytics, etc.) | Every 90 days or on personnel change | Engineering lead |
| Database credentials (operational + analytics) | Every 180 days or on compromise | Infrastructure / DevOps |
| Application session / encryption secrets | Every 180 days (coordinate with active sessions) | Engineering lead |
| Cloud IAM credentials (AWS / GCP / Azure access keys) | Every 90 days; **prefer workload identity / IAM roles over long-lived keys** | Infrastructure / DevOps |
| Webhook signing secrets | Every 90 days or when endpoint changes | Integration owner |

### Rotation procedure

1. Generate the new secret value.
2. Update the secret in the secrets manager / environment for **all environments** (dev, staging, production).
3. Verify the application works with the new secret in **staging before production**.
4. If the old secret cannot be immediately revoked (third party needs propagation time), support **dual-secret acceptance** for a short overlap window (< 24 hours).
5. Revoke the old secret.
6. Log the rotation event (date, secret type, who performed it) in the operations log.

## Emergency rotation runbook

When a secret is known or suspected to be compromised:

1. **Immediate (< 1 hour):**
   - Revoke the compromised secret at the source (provider console, IAM, DB `ALTER USER`).
   - Generate and deploy a new secret to production.
   - If the secret grants data access, assess what data may have been exposed.

2. **Within 4 hours:**
   - Review access logs for the compromised secret for unauthorized usage.
   - Notify affected parties if data exposure is confirmed (per incident-response policy).
   - Document the incident: what was compromised, when it was detected, what was accessed, what was done.

3. **Within 24 hours:**
   - Post-mortem: how was the secret exposed? Update controls to prevent recurrence.
   - Verify the old secret is fully revoked and no longer accepted.

## Least-privilege principle

1. **Scoped API keys.** When a third-party API supports scoped keys (e.g. restricted Stripe keys, AWS IAM policies), create keys with the **minimum permissions** needed for the specific use case. Do not use admin / full-access keys in application code.
2. **Read-only DB credentials.** Read-heavy paths (reporting, analytics, dashboard rendering) use a database user with **read-only** permissions. Write operations use a separate credential with write access.
3. **Environment-specific scope.** Development environments may use broader credentials for convenience, but staging and production must use least-privilege credentials.
4. **Workload identity over static credentials.** In modern cloud (AWS IAM Roles for Service Accounts, GCP Workload Identity, Azure Managed Identities), prefer ambient identity over committed key material. Static keys exist only for legacy integrations.

## Review prompts

- Where does this secret or config value live in **each environment**?
- Is any formerly server-only value now visible to the browser?
- Is rotation, revocation, or disablement documented if the secret is compromised?
- Are example values or debug traces exposing something sensitive?

## Expected evidence

- Config classification note (`safe-to-commit` / `environment-specific` / `secret`).
- Secret storage / rotation note when applicable.
- Explicit statement when no new secrets were introduced despite config changes.

## Companions

- **SEC-03** — transport / cookie / trusted-proxy behavior
- **SEC-04** — logging, PII, and config hygiene
- **SEC-06** — dependency review when credentials flow through new packages
