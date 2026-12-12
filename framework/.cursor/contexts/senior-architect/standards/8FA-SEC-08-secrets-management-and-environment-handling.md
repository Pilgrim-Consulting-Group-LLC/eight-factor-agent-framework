# 8FA-SEC-08 — Secrets management and environment handling

**Applies to:** API keys, cloud credentials, webhook secrets, session secrets, env files, config templates, and any work that changes how sensitive configuration is stored or loaded.

## Rules

1. Never commit real secrets to git; templates may describe key names, not live values.
2. New config values must be classified as one of: safe-to-commit, environment-specific, or secret.
3. Secret-bearing features should document where the secret lives, who supplies it, and what the rotation/disable path is.
4. Frontend-exposed runtime config must be treated as public unless proven otherwise.
5. Changes that expand where a secret is used should be reviewed like new secret introduction, not a small refactor.

## 8figure-specific focus

- Stripe keys and webhook secrets
- Meta / Google ads OAuth tokens, refresh tokens, and webhook signing secrets
- LLM provider API keys (OpenAI, Anthropic, etc.) and per-tenant rate-budget configuration
- AWS credentials or region/config assumptions
- screenshot / proxy / scraping secrets or environment-specific fetch behavior
- auth/session/JWT secret material and Drizzle/MySQL connection strings

## Secret scanning in CI

1. **Pre-commit hook:** Install a secret scanning tool (git-secrets, trufflehog, or detect-secrets) as a pre-commit hook. The hook must scan staged files for patterns matching API keys, tokens, passwords, and private keys.
2. **CI pipeline step:** Add a secret scanning step to the CI pipeline that runs on every PR. This catches secrets that bypass the local pre-commit hook.
3. **Baseline suppression:** When first enabling scanning, generate a baseline of known false positives. Review and update the baseline periodically.
4. **Failure is blocking:** A secret detection finding blocks the PR from merging. There are no exceptions — if it looks like a secret, it must be verified and either removed or added to the false-positive baseline with justification.

## Rotation workflow

| Secret type | Rotation frequency | Owner |
|-------------|-------------------|-------|
| API keys (Stripe, Meta, Google, LLM providers, other third parties) | Every 90 days or on personnel change | Engineering lead |
| OAuth refresh tokens (per-tenant integration credentials) | On user disconnect, scope change, or provider revocation | Integration owner (8FA-INTEGRATIONS-01) |
| Database credentials (MySQL master / read-replica) | Every 180 days or on compromise | Infrastructure/DevOps |
| Session / JWT signing secrets | Every 180 days (coordinate with active sessions; rotate behind a "previous key still accepted" window) | Engineering lead |
| AWS IAM credentials | Every 90 days; prefer IAM roles over long-lived keys | Infrastructure/DevOps |
| Webhook signing secrets | Every 90 days or when the endpoint or provider changes | Integration owner |

### Rotation procedure

1. Generate the new secret value.
2. Update the secret in the environment/secrets manager for **all environments** (dev, staging, production).
3. Verify the application works with the new secret in staging before promoting to production.
4. If the old secret cannot be immediately revoked (e.g., third-party needs time to propagate), support dual-secret acceptance for a short overlap window (< 24 hours).
5. Revoke the old secret.
6. Log the rotation event (date, secret type, who performed it) in the operations log.

## Emergency rotation runbook

When a secret is known or suspected to be compromised:

1. **Immediate (< 1 hour):**
   - Revoke the compromised secret at the source (API provider console, AWS IAM, database `ALTER USER`).
   - Generate and deploy a new secret to production.
   - If the secret grants data access, assess what data may have been exposed.

2. **Within 4 hours:**
   - Review access logs for the compromised secret for unauthorized usage.
   - Notify affected parties if data exposure is confirmed (per incident response policy).
   - Document the incident: what was compromised, when it was detected, what was accessed, what was done.

3. **Within 24 hours:**
   - Post-mortem: how was the secret exposed? Update controls to prevent recurrence.
   - Verify that the old secret is fully revoked and no longer accepted.

## Least-privilege principle

1. **Scoped API keys:** When a third-party API supports scoped keys (Stripe restricted keys, AWS IAM policies), create keys with the minimum permissions needed for the specific use case. Do not use admin/full-access keys in application code.
2. **Read-only DB credentials:** Read-heavy code paths (reporting, analytics, dashboard rendering) should use a database user with read-only permissions. Write operations use a separate credential with write access.
3. **Environment-specific scope:** Development environments may use broader credentials for convenience, but staging and production must use least-privilege credentials.

## Review prompts

- Where does this secret or config value live in each environment?
- Is any formerly server-only value now visible to the browser?
- Is rotation, revocation, or disablement documented if the secret is compromised?
- Are example values or debug traces exposing something sensitive?

## Expected evidence

- config classification note
- secret storage/rotation note when applicable
- explicit statement when no new secrets were introduced despite config changes

## Companions

- **8FA-SEC-03** — transport/cookie/trusted-proxy behavior
- **8FA-SEC-04** — logging, PII, and config hygiene
- **8FA-SEC-06** — dependency review when credentials flow through new packages
- **8FA-OBS-01** — observability and correlation (rotation event logging)
- **8FA-DATA-08** — backup, restore, and disaster recovery (credential recovery after DR)
