# SEC-12 — Rate limiting implementation patterns

**Applies to:** public-facing API endpoints, authentication routes, webhook receivers, proxy paths, and any endpoint where abuse or excessive usage could degrade service for other tenants.
**Enforcement:** `peer-review` (security manager) + `automated:integration-test` asserting `429` shape and `Retry-After` header.
**Tier alignment:** `tier: standard` and `tier: enterprise`; `tier: minimal` may use infra-level rate limiting only.

## Intent

[`SEC-11`](SEC-11-rate-limiting-and-abuse-prevention.md) defines rate-limiting **policy** (what should be limited and why). This shard defines the **implementation patterns** — how to actually build and configure rate limiting.

## Algorithm selection

| Algorithm | Best for | Trade-offs |
|-----------|----------|------------|
| **Fixed window** | Simple per-minute or per-hour limits | Burst at window boundaries; simplest to implement |
| **Sliding window (log or counter)** | Smooth rate enforcement | Slightly more complex; better user experience; counter variant is cheap |
| **Token bucket** | Allowing short bursts within an overall rate | Good for API clients with bursty traffic; requires token tracking |
| **Leaky bucket** | Smoothing irregular traffic | Adds latency; rare in API rate-limit contexts |

**Default recommendation:** sliding window for API endpoints, fixed window for login / auth routes (simpler, and bursts are themselves a security signal).

## Storage choice

| Storage | Multi-server safe | Latency | Notes |
|---------|------------------|---------|-------|
| In-process memory | **No** | Fastest | Resets on deploy; only acceptable for single-process dev environments |
| Local file cache | No | Low | Resets on deploy; not multi-server safe |
| Redis (or compatible KV: Valkey, KeyDB, ElastiCache, Memorystore) | **Yes** | Low (sub-ms) | Standard production choice |
| Memcached | Yes | Low | Acceptable; less Lua-script flexibility than Redis |
| RDBMS counter table | Yes | Higher | Acceptable as a fallback; high write contention risk |
| Edge / CDN (Cloudflare WAF, AWS WAF, Akamai) | Yes | Lowest | First line of defense; combine with app-level for business-rule limits |

**Recommended baseline:** Redis with the keys structured as `ratelimit:{scope}:{identifier}:{window}`.

## Implementation as middleware

Most frameworks support rate limiting as a middleware that runs **before** the route handler:

| Stack family | Where rate-limit middleware lives |
|--------------|----------------------------------|
| Object-oriented backends (Laravel / Symfony / Spring / ASP.NET / CodeIgniter / Rails / Django) | Framework filter / middleware registered in the global pipeline; route attributes select per-route limits |
| Module-style backends (Express / FastAPI / Gin / NestJS) | Middleware function inserted in the request pipeline; route decorators select per-route limits |
| Edge / API gateway | Provider-specific config (AWS API Gateway throttling, Cloudflare WAF rules, Azure APIM, Kong rate-limit plugin) |

The middleware pattern:

1. **Read identifier** (IP / tenant ID / API key) from the request.
2. **Compute the rate-limit key** using the scope + identifier + window.
3. **Increment-and-check** atomically (Redis `INCR` + `EXPIRE`, or Lua script for sliding-window).
4. **If over limit:** short-circuit with `429`, add `Retry-After` header, do **not** invoke the route handler.
5. **If under limit:** add `X-RateLimit-Limit` / `X-RateLimit-Remaining` / `X-RateLimit-Reset` headers (informational) and call the next handler.

## Response shape

When a rate limit is exceeded:

```http
HTTP/1.1 429 Too Many Requests
Content-Type: application/json
Retry-After: 30
X-RateLimit-Limit: 600
X-RateLimit-Remaining: 0
X-RateLimit-Reset: 1735689600

{
  "status": 429,
  "error": "Rate limit exceeded",
  "message": "Too many requests. Please retry after 30 seconds.",
  "retry_after": 30
}
```

Requirements:

1. **`Retry-After` header is mandatory** — tells clients when to retry.
2. **Response body** follows the project's standard API envelope.
3. **Do not leak internal details** (exact limit, current count, identifier used) in the response body. The informational `X-RateLimit-*` headers are fine; the body should not enumerate per-key state.

## Per-tenant tier differentiation

If different plans have different rate limits, store the limit in **tenant config** and look it up at evaluation time. Do **not** hardcode per-tenant exceptions in the middleware.

## Monitoring

1. **Log rate-limit hits** at `warning` level with: `tenant_id`, endpoint, identifier, current count, limit, correlation ID (per [SEC-04](SEC-04-logging-pii-secrets-and-config-hygiene.md)).
2. **Alert thresholds:** alert when a single tenant exceeds their limit > 10 times in 5 minutes — suggests either abuse or a misconfigured integration.
3. **Dashboard visibility:** rate-limit hit rate should be visible alongside request rate and error rate.

## Common pitfalls

- **In-memory storage in a multi-process / multi-server deployment** — limits become per-process, attackers learn how many processes you have.
- **Trusting `X-Forwarded-For` blindly** — see [SEC-03](SEC-03-transport-tls-cookies-and-trusted-proxies.md): use only after configuring trusted proxies.
- **Rate-limit key includes too much variance** (e.g. full URL with query string) — dilutes the limit; attacker can vary one parameter to bypass.
- **No `Retry-After`** — well-behaved clients can't back off correctly; CDN / browser caching of `429` becomes inconsistent.
- **Returning `429` from the route handler instead of the middleware** — too late; the handler's expensive work has already happened.

## Companions

- **SEC-11** — rate-limiting policy
- **SEC-09** — OWASP API4:2023 Unrestricted Resource Consumption
- **SEC-04** — observability / structured logging for rate-limit events
