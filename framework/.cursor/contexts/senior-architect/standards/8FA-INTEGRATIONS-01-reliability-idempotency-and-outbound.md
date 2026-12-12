# 8FA-INTEGRATIONS-01 — API reliability, idempotency, webhooks, and outbound integrations

**Stack:** Node.js 24 + TypeScript 5.9 — `src/server/integrations/`, `src/server/{callRecordingWebhook,watchdogWebhook,emailInbound,slackOAuth,googleOAuth}.ts`, every `*.agent.ts`, every adapter under `integrations/providers/`
**Source heritage:** Adapted from `360/.cursor/contexts/360-senior-architect/standards/PY-09-api-reliability-idempotency-and-outbound.md`. Rewritten for the 8figure stack (tRPC mutations, Drizzle persistence, Node `fetch`/undici, raw-body Express middleware for webhook signatures, modular monolith ports).
**Companions:** 8FA-NODE-06 (async/timeouts/AbortController), 8FA-NODE-03 (error handling), 8FA-SEC-05 (input validation, SSRF), 8FA-SEC-04 (secret resolution + log redaction), 8FA-ARCH-02 (`MetricProvider`, `OAuthProvider`, `WebhookHandler`, `CredentialStore` ports), 8FA-DRIZZLE-01 (idempotency tables), 8FA-DEPLOY-01 (rollout + flags), 8FA-LLM-01 (LLM HTTP follows this standard)

## Intent

8figure's value comes from many integrations (Google Ads, Meta Ads, GA4, GSC, Klaviyo, Shopify, Slack, Monday, CallRail, Fathom, Fireflies, Zoom, …) and inbound webhooks (call-recording providers, Slack interactive, watchdog, email). Make every **mutating tRPC procedure**, **outbound HTTP call**, and **inbound webhook** safe under **retries**, **redelivery**, and **partial failure**. Networks fail; partners replay events; cron jobs overlap. Build for it.

This is the single shard to load whenever a PR adds or modifies an integration adapter, a webhook handler, an OAuth flow, an outbound HTTP call, a mutating tRPC procedure that touches money / billing / external state, or a queue / agent that performs idempotency-sensitive work.

## Rules

### A. Mutating tRPC procedures

1. **Idempotency keys for non-trivial writes.** Any mutation that allocates external resources (creates a third-party integration record, dispatches a Slack/email send, posts to Monday, charges or refunds) accepts a stable `idempotencyKey: string` (UUIDv7 or caller-chosen) on the input schema. The first call writes a row to `idempotencyEntries` (`(scope, key) UNIQUE`, `result` JSON, `createdAt`); subsequent calls with the same `(scope, key)` short-circuit and return the stored result. Read-only `query` procedures are exempt.
2. **Naturally-idempotent mutations document themselves.** If a mutation is idempotent by construction (e.g. `setClientStatus(clientId, status)` is last-write-wins), say so explicitly in the procedure docblock — `// idempotent: yes — last-write-wins on (clientId, status).` This makes "do we need a key here?" answerable from the file, not the conversation.
3. **One mutation, one transaction.** A mutation that writes to MySQL AND issues an outbound HTTP call (e.g. "save the client and then post to Slack") MUST follow the outbox pattern: persist the intent inside the DB transaction, then dispatch outbound via a worker that reads the outbox row. Never let "DB committed, Slack failed" diverge silently.
4. **Mutations are typed-error-safe.** Every mutation surfaces failures as 8FA-NODE-03 domain errors that map to specific tRPC error codes (`NOT_FOUND`, `CONFLICT`, `FAILED_PRECONDITION`, `UNAUTHORIZED`). The client never receives "internal server error: ECONNREFUSED" for a partner outage.

### B. Outbound HTTP

5. **Single outbound HTTP layer.** All outbound calls go through `src/server/_core/httpClient.ts` (or a per-port wrapper that calls into it). It enforces: `AbortSignal.timeout(...)` (default 15s, override per-port), TLS verification on, base-URL allowlist (configured per environment), `User-Agent: 8figure/<version>`, redacted-by-default request/response logging (8FA-SEC-04), per-host concurrency cap. No raw `fetch(externalUrl)` outside this layer.
6. **Bounded retries with backoff + jitter.** Retry policy is **per outbound call site** — not a global default. Allowed: `attempts ∈ [1, 5]`, exponential backoff with full jitter, total wall-clock cap. Retry **only** on: network errors, HTTP 408 / 425 / 429 (respect `Retry-After`), 500 / 502 / 503 / 504. Do NOT retry on 4xx (except 408/425/429), and do NOT retry non-idempotent writes unless the partner accepts an idempotency header (Stripe, Slack, Monday all do — pass it through).
7. **Allowlisted hosts for any URL constructed from input.** When an outbound URL is built from user / partner / DB-stored data (link previews, OAuth redirects, webhook fan-outs, callback URLs), the host MUST be checked against an allowlist before dispatch (8FA-SEC-05 SSRF rules). It is forbidden to call `fetch(row.callbackUrl)` without a check.
8. **Credentials resolve through `CredentialStore`.** Adapters never read `process.env.<PARTNER>_TOKEN` directly. They request credentials via the credential-resolution chain (`CredentialStore` from 8FA-ARCH-02). The chain handles per-tenant tokens, agency-shared tokens, refresh-on-401, and audit logging in one place.
9. **Concurrency caps per partner.** Bulk fetches (cron refresh, backfills) use `p-limit` per partner host (8FA-NODE-06 rule 5) sized to the partner's documented rate limit. The default is conservative (≤ 4); raise it intentionally per port. Adapters expose their concurrency cap as a `meta` constant (8FA-ARCH-02), so a single config change tunes the whole platform.

### C. Inbound webhooks

10. **Signature verification before parse.** Every webhook route MUST verify the partner's signature (HMAC-SHA256 with timestamp, or per-partner equivalent) over the **raw request body** before any JSON parse, business logic, or DB read. Express is configured with `express.raw({ type: 'application/json' })` on webhook routes; routers extract the raw buffer for verification. A failed signature returns 401 with no body and no log of the payload.
11. **Replay window.** Webhook timestamps older than 5 minutes (or the partner's documented window — Stripe is 5m, Slack is 5m) are rejected as replays. Reject with 401; do not 200-OK silently.
12. **Webhook handlers are idempotent on the partner's event ID.** Every webhook handler dedupes on `(partnerSlug, eventId)` against a `webhookEvents` table inside the same transaction that performs the side effect. Re-delivery is a partner's normal behavior, not an error.
13. **Webhook handlers acknowledge fast and process async.** Non-trivial work happens off the request hot path. The handler validates signature, dedupes, persists the event, returns 200/204 within the partner's documented timeout (often 3–10s), and a downstream worker processes it. Don't keep Slack waiting while you score a churn signal.
14. **One webhook concept = one `*.webhook.ts`.** Suffix-driven naming (8FA-ARCH-03). One handler per inbound concept (Slack interactive, Slack events, Stripe, Shopify, call-recording providers). The handler implements the `WebhookHandler` port (8FA-ARCH-02). No mega-router with `if (eventType === ...)` branches.

### D. Cron, agents, and background jobs

15. **Job runs are idempotent on the canonical key.** A daily cron that "refreshes Klaviyo metrics for all clients" MUST behave correctly when run twice in the same day — typically by upserting on `(clientId, date, metricKey)` and never appending. The `ScheduledJob` port (8FA-ARCH-02) declares the canonical key in its `meta`.
16. **Overlap protection.** Long-running jobs (full-day cron refresh, bulk backfill) take a per-job advisory lock (`SELECT GET_LOCK(jobName, 0)` in MySQL) before starting and release it on completion. Two instances stepping on each other is a deployment / restart bug, not a "crons happen sometimes" event.
17. **Dead-letter discipline.** When a job fails after its bounded retries, the failure is recorded in a `jobFailures` table with `(jobSlug, runId, error, occurredAt)` — not just logged. A small read-only admin surface lets the team see "what's failing right now." Silent failure is the worst failure.
18. **Per-tenant fan-out is bounded.** Jobs that iterate "for every agency, for every client" use bounded concurrency (8FA-NODE-06 rule 5) and per-tenant timeouts. One slow tenant cannot block the next.

## BAD / GOOD — outbound HTTP

- **BAD:**
  ```ts
  const res = await fetch(`https://api.partner.com/orders`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${process.env.PARTNER_TOKEN}` },
    body: JSON.stringify(order),
  });
  ```
  No timeout (hangs forever on a slow partner), no retry policy, secret read inline, no allowlist, no idempotency header, errors swallowed.
- **GOOD:**
  ```ts
  const credentials = await ctx.credentialStore.require({ scope: 'partner', tenantId });
  const res = await ctx.http.post('partner', '/orders', order, {
    headers: { 'Idempotency-Key': order.idempotencyKey },
    timeoutMs: 10_000,
    retry: { attempts: 3, on: [408, 425, 429, 500, 502, 503, 504] },
    credentials,
  });
  ```
  All discipline lives in the shared client; adapter stays thin (8FA-ARCH-02 rule 1).

## BAD / GOOD — webhook handler

- **BAD:** Webhook route does `const body = req.body; doWork(body); res.json({ ok: true });` — Express has already JSON-parsed the body so HMAC verification on the raw bytes is impossible, no replay check, no dedup, side effect runs before ack.
- **GOOD:** Route is mounted with `express.raw({ type: '*/*' })`; handler extracts `req.rawBody`, verifies HMAC + timestamp window, parses JSON, dedupes on `(partnerSlug, eventId)`, persists the event row, enqueues async work, returns 204 in < 100ms.

## Verification (PR-reviewable)

- [ ] Mutating tRPC procedures that allocate external state accept (or document the absence of) an `idempotencyKey`.
- [ ] No raw `fetch(...)` to an external host outside `_core/httpClient.ts` or a `*.provider.ts` that calls into it.
- [ ] Every outbound call has an explicit timeout and a documented retry policy (or `attempts: 1` with a comment explaining why).
- [ ] Outbound URLs constructed from data go through host allowlist verification before dispatch.
- [ ] Adapters resolve credentials via `CredentialStore` — no `process.env` reads in adapter code.
- [ ] Webhook routes use `express.raw(...)`, verify signature on the raw body, enforce a replay window, and dedupe on `(partnerSlug, eventId)`.
- [ ] Webhook handlers return within the partner's documented ack timeout; long work is enqueued, not awaited inline.
- [ ] Cron / agent runs upsert on a canonical key (re-run safety) and take an advisory lock if they take more than a few seconds.
- [ ] Job failures land in `jobFailures` (or equivalent), not just `console.error`.
- [ ] Per-partner concurrency caps declared in adapter `meta` (8FA-ARCH-02).

## Design guardrails

1. **Single Responsibility (S):** Reliability concerns (idempotency, retry, timeout, signature verification, dedup) live in **one** layer per concern — the HTTP client, the webhook framework, the outbox worker. Adapters and procedures consume those layers; they don't reimplement them.
2. **Open/Closed (O):** Adding a new partner adapter MUST NOT require editing the HTTP client, the webhook framework, or the credential resolver. New `MetricProvider`, `WebhookHandler`, `OAuthProvider` adapters slot in via 8FA-ARCH-02 ports.
3. **Dependency Inversion (D):** Procedures and services depend on the **port** (`HttpClient`, `WebhookHandler`, `CredentialStore`) — not on `node-fetch`, `undici`, or a specific partner SDK.
4. **Observability is non-negotiable** — every outbound call logs `partnerSlug`, `tenantId`, `endpoint`, `status`, `latencyMs`, `attempt`, `correlationId` (8FA-OBS-01). Without that, "partner is slow" is unfixable.

## Owner persona

Senior Architect (port shape, outbox / advisory-lock conventions) + Senior Security Manager (signature verification, SSRF allowlists, secret resolution chain) + Senior Engineer (per-call invocation, idempotency table writes, dedup checks).

## Companions (load alongside when applicable)

8FA-NODE-06 (async, timeouts, AbortSignal, bounded concurrency), 8FA-NODE-03 (domain errors → tRPC error codes), 8FA-NODE-04 (configuration & secret loading), 8FA-ARCH-01 / 02 / 03 (modular monolith + ports + suffix naming), 8FA-DRIZZLE-01 (idempotency / webhook / outbox tables), 8FA-TRPC-01 (mutation procedure shape), 8FA-DEPLOY-01 (gradual rollout, flags), 8FA-SEC-04 (log redaction), 8FA-SEC-05 (SSRF allowlists, input validation), 8FA-SEC-09 (OWASP API mapping for unsafe consumption + sensitive flows), 8FA-LLM-01 (LLM HTTP is just another integration governed by this shard), 8FA-OBS-01 (per-call observability fields).
