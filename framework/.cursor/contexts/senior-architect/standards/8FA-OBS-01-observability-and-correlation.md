# 8FA-OBS-01 — Observability and correlation

**Stack:** Node.js 24 + TypeScript 5.9 (server) · React 19 + Vite 7 (client) · MySQL 8 · tRPC v11 · Vitest 2
**Applies to:** any change that adds logging, metrics, tracing, error reporting, or otherwise alters observability across the 8figure stack — server (`src/server/`), client (`src/client/`), background jobs / agents / cron, integrations, webhooks.

## Intent

Establish a single source of truth for correlation IDs, structured event schemas, and trace propagation across the 8figure stack. Individual shards cover logging in their own surface (8FA-NODE-03 for the server, 8FA-INTEGRATIONS-01 for outbound HTTP and webhooks, 8FA-LLM-01 for LLM call observability) but this shard is the unifying contract for how a single user action is traced end-to-end across module / service / partner boundaries.

## Correlation ID standard

### Format

Use a UUID v7 string as the correlation ID (sortable by creation time, e.g. `01927d8f-...`). UUID v4 is acceptable for legacy code paths. Never roll a custom ID format.

### Generation

The correlation ID is generated **once** at the entry point of a request:

- **tRPC HTTP request:** Generated in `_core/trpc.ts` request middleware if the inbound request has no `X-Correlation-ID` header. If the header is present and well-formed, **reuse it**.
- **React client (browser):** Generated lazily on first network call from a session and stored on a per-session basis (e.g. on the tRPC client's request init). Sent on every outbound request as `X-Correlation-ID`.
- **Inbound webhook:** Use the partner's event ID as the correlation root when available (e.g. Stripe `evt_…`, Slack `event_id`); otherwise generate a fresh UUID v7. Persist alongside the dedup row (8FA-INTEGRATIONS-01 rule 12).
- **Cron / agent / signal:** Generated at the start of each run; logged as `runId` in the run's first event so it can be filtered.

### Propagation

| Boundary | Mechanism |
|----------|-----------|
| Browser → tRPC HTTP | `X-Correlation-ID` request header set by the tRPC client |
| Server → outbound HTTP (any partner) | `X-Correlation-ID` header on every request issued by `_core/httpClient.ts` (8FA-INTEGRATIONS-01 rule 5) |
| Server → MySQL | Annotated as a SQL comment via Drizzle `withCorrelationId(correlationId)` helper, so slow-query log lines can be matched back to the originating request |
| Server → LLM provider | Tagged in the provider request meta where the SDK supports it (e.g. `metadata: { correlation_id }`); always logged on the local side (8FA-LLM-01 rule 6) |
| Server → background queue / outbox row | Persisted on the row; the consumer reuses it for the duration of the job |
| Server → React client (response) | Echoed in the response header `X-Correlation-ID`; the client stores it for any error report on the page |

### Rules

1. Every log line emitted by any 8figure surface MUST include the correlation ID in the structured field `correlationId`.
2. Every outbound request, queued job, or partner message MUST propagate the correlation ID.
3. Never generate a new correlation ID mid-request — reuse the one established at the entry point. A fan-out to multiple downstream calls reuses the same parent ID; spans / sub-IDs are an extension, not a replacement.
4. The composition root (8FA-ARCH-04) wires correlation-aware logger instances into `AppContext`; business code receives a logger that already carries the request's correlation ID — it does not pass `correlationId` around manually.

## Structured event schema

All log events are emitted as JSON with these required fields:

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | ISO 8601 | When the event occurred |
| `service` | string | Which surface produced the event (`server`, `client`, `agent.<slug>`, `cron.<slug>`, `webhook.<partner>`) |
| `correlationId` | UUID | The request / event correlation ID |
| `agencyId` | number \| null | Agency tenant; null for system-wide / pre-auth events |
| `clientId` | number \| null | Client tenant; null when the action is not client-scoped |
| `userId` | number \| null | Acting user; null for unauthenticated, system, or partner-driven events |
| `level` | string | `debug` \| `info` \| `warn` \| `error` \| `fatal` |
| `action` | string | What happened (`trpc.request`, `db.query`, `http.outbound`, `webhook.received`, `agent.start`, `agent.complete`, `llm.invoke`, …) |
| `durationMs` | number \| null | Duration of the action in milliseconds, if applicable |
| `error` | object \| null | Domain error name + safe message; never the raw stack of an arbitrary exception (8FA-SEC-04) |
| `message` | string | Human-readable description |

### Surface-specific extensions

Each surface MAY add fields beyond the required set. Extensions MUST NOT collide with the required field names.

| Surface | Typical extensions |
|---------|--------------------|
| tRPC procedure | `procedure`, `path`, `httpMethod`, `inputBytes`, `outputBytes` |
| Drizzle / MySQL | `sqlHash`, `rowsAffected`, `connectionId` |
| Outbound HTTP (8FA-INTEGRATIONS-01) | `partnerSlug`, `endpoint`, `status`, `attempt`, `retryAfterMs` |
| Inbound webhook (8FA-INTEGRATIONS-01) | `partnerSlug`, `eventId`, `eventType`, `signatureValid`, `dedupHit` |
| LLM call (8FA-LLM-01) | `provider`, `model`, `tokensIn`, `tokensOut`, `costUsd`, `promptHash` |
| Background job / agent | `runId`, `jobSlug`, `tenantBatchSize`, `failedItems` |
| React client | `route`, `componentName`, `renderTime`, `interactionId` |

## Dashboard and alert expectations

Each surface MUST expose enough observability for health monitoring:

| Surface | Minimum health signals |
|---------|----------------------|
| Server (Express + tRPC) | Request rate, error rate (≥ 4xx and ≥ 5xx separately), p50 / p95 / p99 latency per procedure, active DB pool size |
| React client | Uncaught error rate, INP / LCP / CLS Core Web Vitals (8FA-FE-05), failed mutation rate per slice |
| Drizzle / MySQL | Slow-query log presence, connection pool utilization, deadlock count |
| Outbound integrations | Per-partner success rate, latency p95, retry-rate, credential refresh failures |
| Inbound webhooks | Per-partner accept rate, signature-failure count, dedup-hit rate, ack latency |
| LLM | Per-provider success rate, p95 latency, daily token + cost burn, prompt-validation failure count |
| Background jobs / agents | Per-job success rate, duration p95, jobFailures table count, advisory-lock contention |

When adding a new surface (a new agent, a new partner adapter, a new top-level route family), the work unit MUST document the new surface's health signals and where they are visible.

## 8figure-specific guidance

- **Tenant debugging:** `correlationId` + `agencyId` + `clientId` MUST be queryable together so a support ticket about "Acme Co" can be traced through every surface from one query.
- **MySQL slow-query tracing:** Annotate Drizzle queries with the correlation ID via the `withCorrelationId` helper; slow-query log lines then match 1:1 to originating tRPC procedures.
- **Browser error reporting:** Client-side error reports must include the `correlationId` of the most recent server response so client and server logs can be joined.
- **LLM cost attribution:** Aggregate LLM cost per `agencyId` (and per `clientId` where applicable) using the structured fields above; this is the single source of truth for "how much does customer X cost us in tokens this month."
- **Cron + agent runs:** Each scheduled run emits a `*.start` event and either `*.complete` or `*.failed` with `durationMs` so a dashboard can show "did Klaviyo refresh complete today?" without grepping logs.

## Verification (PR-reviewable)

- [ ] New log call sites use the injected logger from `AppContext` — no `console.log` / inline `pino()` / global logger import.
- [ ] Every new outbound HTTP / queue / partner message propagates the correlation ID (8FA-INTEGRATIONS-01).
- [ ] New procedures / agents / webhooks include the required structured fields above.
- [ ] No new surface is shipped without documented health signals.
- [ ] LLM call sites log the structured fields from 8FA-LLM-01 rule 6 (provider, model, tokens, cost, latency, correlationId) — never the prompt or completion body.

## Companions

- **8FA-NODE-03** — error handling and structured JSON logging on the server.
- **8FA-NODE-06** — async / timeouts (durations measured against `AbortSignal.timeout`).
- **8FA-ARCH-04** — composition root wires logger instances into `AppContext`.
- **8FA-INTEGRATIONS-01** — correlation propagation across outbound HTTP, webhooks, and jobs.
- **8FA-LLM-01** — LLM-specific observability fields (tokens, cost, prompt hash).
- **8FA-SEC-04** — log redaction (PII, secrets) applies to all structured events.
- **8FA-DEPLOY-01** — flag-gated rollouts include observability fields so canary cohorts are measurable.
