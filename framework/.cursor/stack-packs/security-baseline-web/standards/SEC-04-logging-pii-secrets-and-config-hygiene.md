# SEC-04 — Logging, PII, secrets, and config hygiene

**Applies to:** logging changes, config / env handling, new integrations, authentication data, payment / health-sensitive flows, and any feature touching personal or account data.
**Enforcement:** `peer-review` (security manager) + `automated:gitleaks|trufflehog|detect-secrets` for committed secrets + `automated:semgrep` for prohibited log patterns (raw token / password / PII fields).
**Tier alignment:** required across all tiers; the structured-log schema is `tier: standard` and above.

## Rules

1. **Do not commit** secrets, tokens, private URLs, or secret-bearing examples to the repo.
2. Logs and telemetry must **not** contain raw credentials, session tokens, API keys, or secret material. PII must be minimized and redacted where possible.
3. When adding config, **classify** the value as one of: `safe-to-commit`, `environment-specific`, or `secret`.
4. If a feature touches sensitive data, call out **what is stored, what is logged, and what is intentionally omitted**.
5. Sensitive analytics / support / debug output must not become a back door for exposing tenant or payment data.

## PII categories (adapt to your domain)

| PII type | Examples | Default redaction rule |
|----------|----------|------------------------|
| **Email addresses** | User, support, billing email | Mask local part: `j***@example.com` |
| **IP addresses** | Request origin, webhook source | Truncate last octet: `192.168.1.xxx` or hash |
| **Names / identifiers** | Display names, customer IDs | Redact in logs unless needed for support workflow |
| **Payment / financial data** | Card numbers, bank accounts, full payment metadata | **Never log raw**; log only provider-side reference IDs |
| **Health / regulated data** (PHI, etc.) | Conditions, providers, encounters | **Never log raw**; keep entirely out of application logs unless under documented compliance scope |
| **Session replay / DOM data** | Form input values, full DOM snapshots | **Never log raw**; log metadata only (session ID, page URL, duration) |
| **Auth credentials** | Passwords, API keys, session tokens, OAuth tokens, JWTs in full | **Never log under any circumstances** |

## Structured log schema (recommended baseline)

All log events should follow at least this minimum schema (extend per stack as needed):

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `timestamp` | ISO 8601 | Yes | When the event occurred |
| `level` | string | Yes | `debug`, `info`, `warning`, `error`, `critical` |
| `correlation_id` | UUID | Yes | Request / event correlation ID (one ID per inbound request, propagated across services and async jobs) |
| `tenant_id` | string \| null | Yes | Tenant identifier; null for non-tenant-scoped operations |
| `action` | string | Yes | What happened (`auth.login`, `api.request`, `job.fail`, etc.) |
| `message` | string | Yes | Human-readable description |

Production output must be **JSON-formatted**. Human-readable formatting is acceptable in local development only.

## Log retention and access control

1. **Retention:** Application logs ≥ 30 days in production. Security-relevant events (auth events, permission changes, data deletions) ≥ 90 days. Adjust per regulatory regime.
2. **Access control:** Production logs accessible only to the engineering / operations team. Do not expose log endpoints to tenant users.
3. **Log levels in production:** Default `info`. `debug` may be enabled temporarily for incident investigation but **must be disabled afterward** to avoid PII exposure and storage cost.

## Correlation ID propagation

The correlation ID must be included in every log line. The pattern:

1. **Inbound request middleware** generates (or extracts from `X-Correlation-ID` request header) a UUID and stores it in request-scoped context.
2. **All log calls** include it automatically via a logging wrapper.
3. **Outbound calls** to downstream services (HTTP, queue, async job) include the correlation ID in the request headers / message metadata so log lines can be joined across services.

The agnostic core does not mandate a logging library; this pack's recommended baseline pairs cleanly with most structured loggers (Monolog, Winston, Pino, Serilog, structlog, slog, etc.).

## Review prompts

- Could a log line or error payload leak something we would not want in support tooling or shared screenshots?
- Does the feature introduce a new secret or expand where an existing secret is used?
- Is client-visible configuration exposing data that only the server should know?
- Are analytics / export / debugging paths capturing more personal / account data than necessary?

## Expected evidence

- Classification note for new config values (`safe-to-commit` / `environment-specific` / `secret`).
- Explicit statement if sensitive payloads are redacted, omitted, or transformed.
- Note when payment, CRM, cloud, or third-party credentials are introduced or rotated.

## Companions

- **SEC-08** — secrets management and rotation
- **SEC-01** — review triggers
- **`qa-baseline`** stack pack — log assertions in integration tests
