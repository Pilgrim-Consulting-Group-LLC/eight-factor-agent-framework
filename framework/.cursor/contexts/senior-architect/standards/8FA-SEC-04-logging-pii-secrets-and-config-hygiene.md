# 8FA-SEC-04 — Logging, PII, secrets, and config hygiene

**Applies to:** logging changes, config/env handling, new integrations, authentication data, payment/health-sensitive flows, and any feature touching personal or account data.

## Rules

1. Do not commit secrets, tokens, private URLs, or secret-bearing examples to the repo.
2. Logs and telemetry must not contain raw credentials, session tokens, API keys, or secret material. PII should be minimized and redacted where possible.
3. When adding config, document whether the value is secret, environment-specific, or safe to commit.
4. If a feature touches sensitive data, call out what is stored, what is logged, and what is intentionally omitted.
5. Sensitive analytics or support/debug output must not become a back door for exposing tenant or payment data.

## 8figure-specific focus

- Stripe and billing-adjacent payloads
- HubSpot and AWS credentials or callback secrets
- analytics/event data that may include user/account identifiers
- backend and frontend error payloads copied into support workflows or screenshots

## Structured log schema

All log events (Express/tRPC server, React SSR if any, agents/cron jobs, integration workers) must follow this minimum structured schema:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `timestamp` | ISO 8601 | Yes | When the event occurred |
| `level` | string | Yes | `debug`, `info`, `warning`, `error`, `critical` |
| `correlation_id` | UUID v7 | Yes | Request/event correlation ID (per 8FA-OBS-01) |
| `agency_id` | string or null | Yes | Tenant identifier; null for non-tenant-scoped operations |
| `client_id` | string or null | When applicable | Sub-tenant identifier; required when the operation is client-scoped |
| `action` | string | Yes | What happened (`auth.login`, `trpc.<router>.<proc>`, `job.fail`, `llm.call`, `integration.sync`, etc.) |
| `message` | string | Yes | Human-readable description |

Stack-specific fields (per 8FA-OBS-01) may extend this schema but must not conflict with the required fields. Log output must be JSON-formatted in production. Human-readable formatting is acceptable in local development only.

## PII definition for 8figure

The following data types are classified as PII in the 8figure context:

| PII type | Examples | Redaction rule |
|----------|----------|---------------|
| **Email addresses** | User email, support contact, billing email | Hash or mask: `k***@example.com` |
| **IP addresses** | Request origin IP, webhook source IP | Truncate to /24: `192.168.1.xxx` or hash |
| **Site names / URLs** | Customer website URLs, custom domains | Acceptable in internal logs; redact in external/shared logs |
| **Billing identifiers** | Stripe customer ID, invoice numbers, payment method details | Never log payment method details; Stripe IDs acceptable in internal logs |
| **Session replay data** | DOM snapshots, user interaction recordings, form input values | Never log raw replay data; log metadata only (session ID, page URL, duration) |
| **Auth credentials** | Passwords, API keys, session tokens, OAuth tokens | Never log under any circumstances |

## PII redaction patterns

Redaction lives in a single helper module on the server (e.g. `src/server/_core/log/redact.ts`) so every call site goes through the same transform. Do not inline regexes at log call sites.

```ts
// src/server/_core/log/redact.ts
export function redactEmail(email: string): string {
  const [local, domain] = email.split("@");
  if (!local || !domain) return "***";
  return `${local[0]}***@${domain}`;
}

export function redactIp(ip: string): string {
  return ip.replace(/\.\d+$/, ".xxx");
}
```

```ts
// Usage at a tRPC/service boundary
ctx.log.info({
  action: "auth.login",
  agency_id: ctx.agencyId,
  email: redactEmail(user.email),
  ip: redactIp(ctx.req.ip),
});
```

For the React client, never log PII to `console.*` or to the analytics pipeline. If a debug log is needed in development only, gate it on `import.meta.env.DEV` and pass values through the same redaction helpers (or a client-side mirror).

## Log retention and access control

1. **Retention:** Application logs must be retained for at least 30 days in production. Security-relevant logs (auth events, permission changes, data deletions) must be retained for at least 90 days.
2. **Access control:** Production logs must be accessible only to the engineering and operations team. Do not expose log endpoints or log files to tenant users.
3. **Log levels in production:** Default production log level is `info`. Debug logging may be enabled temporarily for incident investigation but must be disabled afterward to avoid PII exposure and storage costs.

## Correlation ID propagation

The correlation ID (per 8FA-OBS-01) must be included in every log line:

1. **Express ingress:** The `correlationId` middleware in `src/server/_core/http/` reads `X-Correlation-ID` from the inbound request, generates a UUID v7 if absent, and stores it on the request via `AsyncLocalStorage`. The shared logger (`ctx.log`) reads from that store on every call.
2. **tRPC procedures:** The `AppContext` propagates the correlation ID into services and repositories so domain-level logs and `ctx.log.error` events carry the same ID.
3. **Outbound calls (8FA-INTEGRATIONS-01):** The shared HTTP client must forward the correlation ID as a request header (`X-Correlation-ID`) so external integration logs can be joined.
4. **LLM calls (8FA-LLM-01):** The provider port records the correlation ID in the LLM call metadata table so prompt/response audit rows can be joined to the originating tRPC request.
5. **Background jobs / agents:** Cron handlers and signal/agent runners generate a fresh correlation ID per invocation and stamp it on every log line and DB row written for that run.

## Review prompts

- Could a log line or error payload leak something we would not want in support tooling or shared screenshots?
- Does the feature introduce a new secret or expand where an existing secret is used?
- Is client-visible configuration exposing data that only the server should know?
- Are analytics, export, or debugging paths capturing more personal/account data than necessary?

## Expected evidence

- classification note for new config values
- explicit statement if sensitive payloads are redacted, omitted, or transformed
- note when payment, CRM, or cloud credentials are introduced or rotated

## Companions

- **8FA-SEC-01** — baseline review triggers
- **8FA-SEC-08** — secrets management and environment handling
- **8FA-DATA-01** — data store and migration concerns
- **8FA-NODE-03** — error handling, domain errors, and structured logging on the server
- **8FA-OBS-01** — observability and correlation (unified log schema, correlation ID standard)
