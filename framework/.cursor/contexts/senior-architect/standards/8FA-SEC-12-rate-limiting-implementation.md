# 8FA-SEC-12 — Rate limiting implementation

**Stack:** Node.js 24 + TypeScript 5.9 — Express + tRPC v11 (`src/server/_core/`), Redis or MySQL-backed counters, agency-scoped tiering
**Applies to:** public-facing tRPC procedures, authentication routes, webhook receivers, proxy paths, and any endpoint where abuse or excessive usage could degrade service for other tenants.

## Intent

8FA-SEC-11 defines rate limiting **policy** (what should be limited and why). This shard defines the **implementation patterns** — how to actually build and configure rate limiting in 8figure's tRPC + Express server.

## Algorithm selection

| Algorithm | Best for | Trade-offs |
|-----------|----------|------------|
| **Fixed window** | Simple per-minute / per-hour limits | Burst at window boundaries; simplest to implement |
| **Sliding window** | Smooth rate enforcement | Slightly more complex; better user experience |
| **Token bucket** | Allowing short bursts within an overall rate | Good for API clients with bursty traffic; requires token tracking |

**Default recommendation:** Sliding window for general tRPC procedures, fixed window for login / auth procedures (simpler, and bursts are a security signal).

## Implementation in 8figure

### Where it lives

Rate limiting is implemented as a **tRPC middleware** on a dedicated procedure base class in `src/server/_core/trpc.ts` (per 8FA-TRPC-01 rule 5):

1. Define a `rateLimitMiddleware({ scope, limit, windowSec })` factory.
2. Compose it onto a base procedure (e.g. `rateLimitedPublicProcedure`, `rateLimitedAuthProcedure`).
3. Routers opt in by using the appropriate base procedure — **never** by inlining the middleware in a single procedure body.

For Express-mounted routes that are not tRPC (raw webhooks under `express.raw(...)`, the file proxy under `/proxy/...`), wrap the route with an equivalent `rateLimitMiddleware` Express handler that shares the same counter store.

### Counter storage

Use **Redis** (via the project's shared Redis client, injected through `AppContext` per 8FA-ARCH-04) for rate-limit counters. Redis is chosen for atomic increment + TTL semantics. Single-process development environments may fall back to an in-memory `Map`, but production deployments MUST use Redis so the limit is consistent across server instances.

Key format: `ratelimit:{scope}:{identifier}:{window}`

- `scope` — the procedure / route group / endpoint name.
- `identifier` — the `agencyId` (preferred), the user ID, or the source IP (fallback for unauthenticated routes).
- `window` — the time window bucket (e.g. `2026-04-23T14:30` for per-minute windows).

### Per-tenant limits

| Scope | Identifier | Default limit | Notes |
|-------|-----------|---------------|-------|
| General tRPC procedures | `agencyId` | 600 req / min | Per-tenant, not per-user |
| Auth procedures (login, password reset, MFA) | Source IP | 10 req / min | Brute-force protection |
| Inbound webhook receivers | Partner slug + source IP | 120 req / min | Replay-flood protection — distinct from signature verification (8FA-INTEGRATIONS-01) |
| Proxy / downloader paths | `agencyId` + IP | 30 req / min | Abuse prevention for outbound-fetch endpoints |

Tenant-tier differentiation: if different plans have different rate limits, store the limit in the agency / plan config (loaded via `AppContext`) and look it up at evaluation time. Do not hardcode per-tenant exceptions.

## Response handling

When a rate limit is exceeded:

```http
HTTP/1.1 429 Too Many Requests
Content-Type: application/json
Retry-After: 30

{
  "error": {
    "code": "TOO_MANY_REQUESTS",
    "message": "Too many requests. Please retry after 30 seconds.",
    "data": { "retryAfter": 30 }
  }
}
```

Requirements:

1. **`Retry-After` header** is mandatory — tells clients when to retry.
2. **Response body** follows the tRPC error envelope (per 8FA-TRPC-01) — `TRPCError` with code `TOO_MANY_REQUESTS`.
3. **Do not leak internal details** (exact limit, current count, or identifier used for limiting).

## Monitoring

1. **Log rate-limit hits** at `warn` level with: `agencyId`, `procedure`, `identifier`, `currentCount`, `limit`, and `correlationId` (per 8FA-OBS-01).
2. **Alert thresholds:** alert when a single `agencyId` exceeds its limit more than 10 times in 5 minutes — this suggests either abuse or a misconfigured integration.
3. **Dashboard visibility:** rate-limit hit rate must be visible in operational dashboards alongside request rate and error rate.

## 8figure-specific guidance

- **Outbound-fetch / proxy endpoints** are high-abuse-risk paths — apply aggressive per-tenant + per-IP limits and pair with the SSRF allowlist from 8FA-INTEGRATIONS-01 + 8FA-SEC-05.
- **Stripe / Slack / Shopify webhook endpoints** must be rate-limited but with a higher ceiling (these partners send bursts during subscription / interactive events). The first line of defense for partner webhooks is **signature verification** (8FA-INTEGRATIONS-01); rate limiting is the second line.
- **LLM-fronting procedures** (anything that calls into 8FA-LLM-01) MUST be rate-limited per `agencyId` to bound runaway cost; combine with the per-call `maxTokens` cap and agentic-loop budget from 8FA-LLM-01 rule 7.

## Companions

- **8FA-SEC-11** — Rate limiting, throttling, and abuse prevention (policy)
- **8FA-TRPC-01** — Procedure base classes where rate-limit middleware is registered
- **8FA-ARCH-04** — `AppContext` injection of Redis client and config
- **8FA-INTEGRATIONS-01** — Webhook signature verification (the layer underneath rate limiting for partner traffic)
- **8FA-SEC-09** — OWASP API security alignment (API4:2023 — unrestricted resource consumption)
- **8FA-SEC-05** — Input validation + outbound trust (paired enforcement on proxy endpoints)
- **8FA-LLM-01** — Per-tenant LLM cost containment
- **8FA-OBS-01** — Observability and correlation (logging rate-limit events)
